import CardBots
import CardEngine
import SampleGames
import Testing

struct WarTests {
    private let players = (1...2).map(PlayerID.init)
    private let rules = WarRules()

    /// Piles are listed from the bottom, so the last card is turned over first.
    private func position(_ first: [Rank], _ second: [Rank]) throws -> WarRules.State {
        let cards = (first + second).enumerated().map {
            Card(id: $0.offset, face: .standard($0.element, .spades))
        }
        var table = try CardTable(zones: WarRules.zones(for: players), cards: cards, in: WarRules.pile(players[0]))
        try table.move(Array(first.count..<cards.count), to: WarRules.pile(players[1]))
        let setup = RoundSetup(table: table, turns: TurnOrder(players: players), details: WarRules.Details())
        return GameState(setup, round: 1, scores: ScoreBoard(players: players))
    }

    private func playTrick(_ state: inout WarRules.State) throws {
        var generator = SeededGenerator(seed: 1)
        for player in players {
            try rules.perform(.turnOver, by: player, in: &state, using: &generator)
        }
    }

    private func pileCounts(_ state: WarRules.State) throws -> [Int] {
        try players.map { try state.table.zone(WarRules.pile($0)).cards.count }
    }

    @Test func aceBeatsKing() throws {
        var state = try position([.two, .ace], [.three, .king])
        try playTrick(&state)
        #expect(try pileCounts(state) == [3, 1])
        #expect(rules.roundScores(in: state) == nil)
    }

    @Test func equalCardsLeadToWar() throws {
        var state = try position(
            [.two, .queen, .four, .four, .four, .nine],
            [.two, .jack, .five, .five, .five, .nine]
        )
        try playTrick(&state)
        #expect(try pileCounts(state) == [5, 5])
        try playTrick(&state)
        #expect(try pileCounts(state) == [11, 1])
    }

    @Test func aShortPileGoesToWarWithWhatItHas() throws {
        var state = try position([.king, .nine], [.two, .three, .four, .five, .six, .nine])
        try playTrick(&state)
        try playTrick(&state)
        #expect(try pileCounts(state) == [7, 1])
    }

    @Test func runningOutDuringWarLoses() throws {
        var state = try position([.nine], [.two, .nine])
        try playTrick(&state)
        #expect(rules.roundScores(in: state) == [players[0]: 0, players[1]: 1])
    }
}
