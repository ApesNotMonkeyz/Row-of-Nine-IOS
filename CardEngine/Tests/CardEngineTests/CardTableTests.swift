import CardBots
import CardEngine
import Foundation
import Testing

struct CardTableTests {
    private let anna = PlayerID(rawValue: 1)
    private let bo = PlayerID(rawValue: 2)
    private let stock = ZoneID("stock")
    private let discard = ZoneID("discard")
    private var annasCards: ZoneID { ZoneID("held", owner: anna) }
    private var bosCards: ZoneID { ZoneID("held", owner: bo) }
    private var annasGrid: ZoneID { ZoneID("grid", owner: anna) }

    private var zones: [CardZone] {
        [
            CardZone(id: stock, arrangement: .pile),
            CardZone(id: discard, arrangement: .pile),
            CardZone(id: annasCards, arrangement: .fan, ownerSeesFaceDownCards: true),
            CardZone(id: bosCards, arrangement: .fan, ownerSeesFaceDownCards: true),
            CardZone(id: annasGrid, arrangement: .grid(columns: 3))
        ]
    }

    private func makeTable(deckCount: Int = 1) throws -> CardTable {
        let cards = DeckConfiguration(deckCount: deckCount).makeCards()
        return try CardTable(zones: zones, cards: cards, in: stock)
    }

    private func ids(_ table: CardTable, _ zone: ZoneID) throws -> [Int] {
        try table.zone(zone).cards.map(\.card.id)
    }

    @Test func dealsInTurnFromTheTop() throws {
        var table = try makeTable()
        try table.deal(cardsEach: 2, from: stock, to: [annasCards, bosCards])
        #expect(try ids(table, annasCards) == [51, 49])
        #expect(try ids(table, bosCards) == [50, 48])
        #expect(try ids(table, stock).count == 48)
    }

    @Test func turningTheDiscardPileOverReversesIt() throws {
        var table = try makeTable()
        try table.moveTop(3, from: stock, to: discard, faceUp: true)
        #expect(try ids(table, discard) == [51, 50, 49])
        try table.moveTop(3, from: discard, to: stock, faceUp: false)
        #expect(try table == makeTable())
    }

    @Test func rearrangesCardsWithinAZone() throws {
        var table = try makeTable()
        try table.move([0, 1, 2, 3], to: annasCards)
        try table.move([0], to: annasCards, at: .index(2))
        #expect(try ids(table, annasCards) == [1, 2, 0, 3])
        try table.move([3], to: annasCards, at: .bottom)
        #expect(try ids(table, annasCards) == [3, 1, 2, 0])
    }

    @Test func swappedCardsTakeEachOthersPlace() throws {
        var table = try makeTable()
        try table.move([0, 1, 2], to: annasGrid)
        try table.move([9], to: discard, faceUp: true)
        try table.swap(9, 1)
        #expect(try ids(table, annasGrid) == [0, 9, 2])
        #expect(try ids(table, discard) == [1])
        #expect(try table.zone(annasGrid).cards[1].isFaceUp)
    }

    @Test func onlyTheOwnerSeesHeldCards() throws {
        var table = try makeTable()
        try table.move([7], to: annasCards)
        let card = try table.zone(annasCards).cards[0].card
        func seen(by viewer: PlayerID?) -> [TableSnapshot.SeenCard]? {
            table.snapshot(for: viewer).zones.first { $0.id == annasCards }?.cards
        }
        #expect(seen(by: anna) == [.visible(card, isFaceUp: false)])
        #expect(seen(by: bo) == [.hidden])
        #expect(seen(by: nil) == [.hidden])
    }

    @Test func faceDownGridIsHiddenEvenFromItsOwnerUntilTurned() throws {
        var table = try makeTable()
        try table.move([7, 8], to: annasGrid)
        try table.turn(8, faceUp: true)
        let card = try table.zone(annasGrid).cards[1].card
        for viewer in [anna, bo] {
            let grid = table.snapshot(for: viewer).zones.first { $0.id == annasGrid }
            #expect(grid?.cards == [.hidden, .visible(card, isFaceUp: true)])
        }
    }

    @Test func failedRequestsLeaveTheTableUntouched() throws {
        var table = try makeTable()
        let before = table
        let nowhere = ZoneID("nowhere")
        #expect(throws: CardTableError.unknownZone(nowhere)) { try table.move([1], to: nowhere) }
        #expect(throws: CardTableError.unknownCard(99)) { try table.move([1, 99], to: discard) }
        #expect(throws: CardTableError.repeatedCard(1)) { try table.move([1, 1], to: discard) }
        #expect(throws: CardTableError.invalidPosition(1)) {
            try table.move([1], to: discard, at: .index(1))
        }
        #expect(throws: CardTableError.notEnoughCards(stock)) {
            try table.moveTop(53, from: stock, to: discard)
        }
        #expect(throws: CardTableError.notEnoughCards(stock)) {
            try table.deal(cardsEach: 27, from: stock, to: [annasCards, bosCards])
        }
        #expect(throws: CardTableError.unknownZone(nowhere)) {
            try table.deal(cardsEach: 1, from: stock, to: [annasCards, nowhere])
        }
        #expect(table == before)
    }

    @Test func rejectsRepeatedCardsAndZones() {
        let card = Card(id: 0, face: .joker)
        #expect(throws: CardTableError.repeatedCard(0)) {
            try CardTable(zones: zones, cards: [card, card], in: stock)
        }
        #expect(throws: CardTableError.repeatedZone(stock)) {
            try CardTable(zones: zones + [zones[0]], cards: [], in: stock)
        }
    }

    @Test func noCardIsLostOrCopiedInThousandsOfRandomMoves() throws {
        var generator = SeededGenerator(seed: 1)
        var table = try makeTable(deckCount: 3)
        let everyCard = DeckConfiguration(deckCount: 3).makeCards()
        let places = zones.map(\.id)

        for _ in 0..<5_000 {
            let card = Int.random(in: 0..<156, using: &generator)
            let other = Int.random(in: 0..<156, using: &generator)
            let place = places[Int.random(in: 0..<places.count, using: &generator)]
            switch Int.random(in: 0..<4, using: &generator) {
            case 0: try table.move(card == other ? [card] : [card, other], to: place, at: .bottom)
            case 1: try table.swap(card, other)
            case 2: try table.turn(card, faceUp: Bool.random(using: &generator))
            default: try table.shuffle(place, using: &generator)
            }
        }

        let cards = table.zones.flatMap(\.cards).map(\.card)
        #expect(cards.sorted { $0.id < $1.id } == everyCard)
    }

    @Test func survivesSavingAndLoading() throws {
        var table = try makeTable()
        try table.deal(cardsEach: 5, from: stock, to: [annasCards, annasGrid], faceUp: true)
        let data = try JSONEncoder().encode(table)
        #expect(try JSONDecoder().decode(CardTable.self, from: data) == table)
    }

    @Test func refusesToLoadATableWithACopiedCard() throws {
        let table = try CardTable(zones: zones, cards: [Card(id: 0, face: .joker), Card(id: 1, face: .joker)], in: stock)
        let json = String(decoding: try JSONEncoder().encode(table), as: UTF8.self)
        let damaged = json.replacing("\"id\":1", with: "\"id\":0")
        #expect(damaged != json)
        #expect(throws: CardTableError.repeatedCard(0)) {
            try JSONDecoder().decode(CardTable.self, from: Data(damaged.utf8))
        }
    }
}
