import CardEngine

/// War, for two players. Both turn over their top card and the higher one takes all, aces
/// high. If they are equal, each adds up to three cards face down and one face up, and
/// those are compared. A player without cards at that point has lost.
///
/// Cards won are shuffled before they go to the bottom of the winner's pile, since games
/// could otherwise go in circles for ever.
public struct WarRules: GameRules {
    public enum Action: Hashable, Codable, Sendable {
        case turnOver
    }

    public struct Details: Hashable, Codable, Sendable {
        /// Whether one player has turned over a card that the other has yet to answer.
        public var isWaitingForAnswer = false

        public init() {}
    }

    public static func pile(_ player: PlayerID) -> ZoneID { ZoneID("pile", owner: player) }
    public static func played(_ player: PlayerID) -> ZoneID { ZoneID("played", owner: player) }

    public let id = "war"
    public let playerCount = 2...2
    public let winner = ScoreBoard.Winner.highestTotal

    public init() {}

    public static func zones(for players: [PlayerID]) -> [CardZone] {
        players.flatMap { player in
            [
                CardZone(id: pile(player), arrangement: .pile),
                CardZone(id: played(player), arrangement: .row)
            ]
        }
    }

    public func setUpRound(
        _ round: Int,
        scores: ScoreBoard,
        using generator: inout some RandomNumberGenerator
    ) throws -> RoundSetup<Details> {
        let players = scores.players
        let stock = ZoneID("stock")
        var table = try CardTable(
            zones: [CardZone(id: stock, arrangement: .pile)] + Self.zones(for: players),
            cards: DeckConfiguration(deckCount: 1).makeCards(),
            in: stock
        )
        try table.shuffle(stock, using: &generator)
        try table.deal(cardsEach: 26, from: stock, to: players.map(Self.pile))
        return RoundSetup(table: table, turns: TurnOrder(players: players), details: Details())
    }

    public func legalActions(for player: PlayerID, in state: State) -> [Action] {
        player == state.turns.current ? [.turnOver] : []
    }

    public func perform(
        _ action: Action,
        by player: PlayerID,
        in state: inout State,
        using generator: inout some RandomNumberGenerator
    ) throws {
        let pile = Self.pile(player)
        let played = Self.played(player)
        if state.table.cards(in: played).isEmpty == false {
            let faceDown = min(3, state.table.cards(in: pile).count - 1)
            try state.table.moveTop(faceDown, from: pile, to: played, faceUp: false)
        }
        try state.table.moveTop(from: pile, to: played, faceUp: true)
        state.turns.advance()

        state.details.isWaitingForAnswer.toggle()
        if state.details.isWaitingForAnswer == false {
            try settle(&state, using: &generator)
        }
    }

    /// Gives all the played cards to whoever has the higher one, if they differ.
    private func settle(_ state: inout State, using generator: inout some RandomNumberGenerator) throws {
        let players = state.turns.players
        let values = players.map { Self.value(state.table.cards(in: Self.played($0)).last) }
        guard values[0] != values[1] else { return }

        let winner = values[0] > values[1] ? players[0] : players[1]
        var won = players.flatMap { state.table.cards(in: Self.played($0)) }.map(\.card.id)
        won.shuffle(using: &generator)
        try state.table.move(won, to: Self.pile(winner), at: .bottom, faceUp: false)
    }

    public func roundScores(in state: State) -> [PlayerID: Int]? {
        guard state.details.isWaitingForAnswer == false else { return nil }
        let players = state.turns.players
        let points = players.map { state.table.cards(in: Self.pile($0)).isEmpty ? 0 : 1 }
        guard points.contains(0) else { return nil }
        return Dictionary(uniqueKeysWithValues: zip(players, points))
    }

    public func isGameOver(_ scores: ScoreBoard) -> Bool {
        true
    }

    private static func value(_ tableCard: TableCard?) -> Int {
        guard case .standard(let rank, _) = tableCard?.card.face else { return 0 }
        return rank == .ace ? 14 : rank.rawValue
    }
}
