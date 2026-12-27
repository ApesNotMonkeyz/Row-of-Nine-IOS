import CardBots
import CardEngine
import SampleGames
import Testing

struct CrazyEightsTests {
    private let players = (1...2).map(PlayerID.init)
    private let rules = CrazyEightsRules()

    /// Card ids follow the order: first the discard pile, then each player's cards, then the stock.
    private func position(
        discard: [CardFace],
        held: [[CardFace]],
        stock: [CardFace] = []
    ) throws -> CrazyEightsRules.State {
        let cards = (discard + held.flatMap { $0 } + stock).enumerated().map { Card(id: $0.offset, face: $0.element) }
        var table = try CardTable(
            zones: CrazyEightsRules.zones(for: players),
            cards: cards,
            in: CrazyEightsRules.stock
        )
        try table.move(Array(0..<discard.count), to: CrazyEightsRules.discard, faceUp: true)
        var next = discard.count
        for (player, faces) in zip(players, held) {
            try table.move(Array(next..<next + faces.count), to: CrazyEightsRules.held(player))
            next += faces.count
        }
        let setup = RoundSetup(
            table: table,
            turns: TurnOrder(players: players),
            details: CrazyEightsRules.Details()
        )
        return GameState(setup, round: 1, scores: ScoreBoard(players: players))
    }

    private func perform(_ actions: [CrazyEightsRules.Action], in state: inout CrazyEightsRules.State) throws {
        var generator = SeededGenerator(seed: 1)
        for action in actions {
            let player = state.turns.current
            try #require(rules.isLegal(action, by: player, in: state))
            try rules.perform(action, by: player, in: &state, using: &generator)
        }
    }

    @Test func followsSuitOrRankAndEightsAlwaysFit() throws {
        let state = try position(
            discard: [.standard(.five, .hearts)],
            held: [
                [.standard(.king, .hearts), .standard(.five, .clubs), .standard(.king, .clubs), .standard(.eight, .clubs)],
                [.standard(.two, .hearts)]
            ],
            stock: [.standard(.three, .spades)]
        )
        let eights = Suit.allCases.map { CrazyEightsRules.Action.play(4, suit: $0) }
        #expect(rules.legalActions(for: players[0], in: state)
            == [.play(1, suit: nil), .play(2, suit: nil)] + eights + [.draw])
        #expect(rules.legalActions(for: players[1], in: state).isEmpty)
    }

    @Test func theChosenSuitMustBeFollowed() throws {
        var state = try position(
            discard: [.standard(.five, .hearts)],
            held: [
                [.standard(.eight, .clubs), .standard(.two, .clubs)],
                [.standard(.ace, .clubs), .standard(.ace, .spades)]
            ]
        )
        try perform([.play(1, suit: .spades)], in: &state)
        let plays = rules.legalActions(for: players[1], in: state).filter { $0 != .draw }
        #expect(plays == [.play(4, suit: nil)])
    }

    @Test func drawsAtMostThreeCardsAndReusesTheDiscardPile() throws {
        var state = try position(
            discard: [.standard(.two, .clubs), .standard(.three, .clubs), .standard(.five, .hearts)],
            held: [[.standard(.king, .clubs)], [.standard(.king, .spades)]],
            stock: [.standard(.four, .clubs)]
        )
        try perform([.draw, .draw, .draw], in: &state)
        #expect(try state.table.zone(CrazyEightsRules.discard).cards.map(\.card.id) == [2])
        #expect(rules.legalActions(for: players[0], in: state) == [.pass])
    }

    @Test func endsWhenNobodyCanPlayOrDraw() throws {
        var state = try position(
            discard: [.standard(.five, .hearts)],
            held: [[.standard(.king, .clubs)], [.standard(.eight, .spades), .standard(.ace, .spades)]]
        )
        try perform([.pass], in: &state)
        #expect(rules.roundScores(in: state) == nil)
        #expect(rules.legalActions(for: players[1], in: state).contains(.pass) == false)

        state = try position(
            discard: [.standard(.five, .hearts)],
            held: [[.standard(.king, .clubs)], [.standard(.ace, .spades)]]
        )
        try perform([.pass, .pass], in: &state)
        #expect(rules.roundScores(in: state) == [players[0]: 10, players[1]: 1])
    }

    @Test func cardsLeftCountAgainstTheirHolder() throws {
        var state = try position(
            discard: [.standard(.five, .hearts)],
            held: [
                [.standard(.king, .hearts)],
                [.standard(.eight, .spades), .standard(.queen, .spades), .standard(.ace, .clubs), .standard(.seven, .clubs)]
            ]
        )
        try perform([.play(1, suit: nil)], in: &state)
        #expect(rules.roundScores(in: state) == [players[0]: 0, players[1]: 68])
    }
}
