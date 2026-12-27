import CardEngine

/// Crazy eights (vri åtter) for two to seven players. Follow suit or rank; an eight can
/// always be played and changes the suit. A player may draw up to three cards in a turn.
///
/// The round ends when someone has no cards left, or when nobody can play or draw. Cards
/// left count against their holder, and the lowest total wins once someone reaches 100.
public struct CrazyEightsRules: GameRules {
    public enum Action: Hashable, Codable, Sendable {
        /// `suit` is the new suit when playing an eight, otherwise `nil`.
        case play(Card.ID, suit: Suit?)
        case draw
        case pass
    }

    public struct Details: Hashable, Codable, Sendable {
        /// The suit chosen with the eight on top of the discard pile.
        public var chosenSuit: Suit?
        public var drawnThisTurn = 0
        /// How many players in a row have passed because there was nothing to draw.
        public var blockedPasses = 0

        public init() {}
    }

    public static let stock = ZoneID("stock")
    public static let discard = ZoneID("discard")
    public static func held(_ player: PlayerID) -> ZoneID { ZoneID("held", owner: player) }

    public let id = "crazy-eights"
    public let playerCount = 2...7
    public let winner = ScoreBoard.Winner.lowestTotal

    public init() {}

    public static func zones(for players: [PlayerID]) -> [CardZone] {
        [CardZone(id: stock, arrangement: .pile), CardZone(id: discard, arrangement: .pile)]
            + players.map { CardZone(id: held($0), arrangement: .fan, ownerSeesFaceDownCards: true) }
    }

    public func setUpRound(
        _ round: Int,
        scores: ScoreBoard,
        using generator: inout some RandomNumberGenerator
    ) throws -> RoundSetup<Details> {
        let players = scores.players
        var table = try CardTable(
            zones: Self.zones(for: players),
            cards: DeckConfiguration(deckCount: players.count > 4 ? 2 : 1).makeCards(),
            in: Self.stock
        )
        try table.shuffle(Self.stock, using: &generator)
        try table.deal(
            cardsEach: players.count == 2 ? 7 : 5,
            from: Self.stock,
            to: players.map(Self.held)
        )
        // The first card in the discard pile must not be an eight.
        while let top = table.cards(in: Self.stock).last, Self.isEight(top.card) {
            try table.move([top.card.id], to: Self.stock, at: .bottom)
        }
        try table.moveTop(from: Self.stock, to: Self.discard, faceUp: true)

        let first = players[(round - 1) % players.count]
        return RoundSetup(
            table: table,
            turns: TurnOrder(players: players, first: first),
            details: Details()
        )
    }

    // MARK: Actions

    public func legalActions(for player: PlayerID, in state: State) -> [Action] {
        guard player == state.turns.current else { return [] }
        let plays = state.table.cards(in: Self.held(player)).flatMap { waysToPlay($0.card, in: state) }
        let mayDraw = state.details.drawnThisTurn < 3 && canDraw(in: state)
        if mayDraw { return plays + [.draw] }
        // Someone who has drawn three cards may keep a playable card back.
        return plays.isEmpty || state.details.drawnThisTurn == 3 ? plays + [.pass] : plays
    }

    private func waysToPlay(_ card: Card, in state: State) -> [Action] {
        if Self.isEight(card) { return Suit.allCases.map { .play(card.id, suit: $0) } }
        guard case .standard(let rank, let suit) = card.face,
              case .standard(let topRank, let topSuit) = state.table.cards(in: Self.discard).last?.card.face
        else { return [] }
        let matches = if let chosen = state.details.chosenSuit {
            suit == chosen
        } else {
            suit == topSuit || rank == topRank
        }
        return matches ? [.play(card.id, suit: nil)] : []
    }

    private func canDraw(in state: State) -> Bool {
        state.table.cards(in: Self.stock).isEmpty == false
            || state.table.cards(in: Self.discard).count > 1
    }

    public func perform(
        _ action: Action,
        by player: PlayerID,
        in state: inout State,
        using generator: inout some RandomNumberGenerator
    ) throws {
        switch action {
        case .play(let card, let suit):
            try state.table.move([card], to: Self.discard, faceUp: true)
            state.details.chosenSuit = suit
            state.details.blockedPasses = 0
            endTurn(in: &state)
        case .draw:
            if state.table.cards(in: Self.stock).isEmpty {
                let used = state.table.cards(in: Self.discard).dropLast().map(\.card.id)
                try state.table.move(used, to: Self.stock, faceUp: false)
                try state.table.shuffle(Self.stock, using: &generator)
            }
            try state.table.moveTop(from: Self.stock, to: Self.held(player), faceUp: false)
            state.details.drawnThisTurn += 1
            state.details.blockedPasses = 0
        case .pass:
            state.details.blockedPasses = canDraw(in: state) ? 0 : state.details.blockedPasses + 1
            endTurn(in: &state)
        }
    }

    private func endTurn(in state: inout State) {
        state.details.drawnThisTurn = 0
        state.turns.advance()
    }

    // MARK: Scoring

    public func roundScores(in state: State) -> [PlayerID: Int]? {
        let players = state.turns.players
        let held = players.map { state.table.cards(in: Self.held($0)).map(\.card) }
        let isBlocked = state.details.blockedPasses >= players.count
        guard isBlocked || held.contains(where: \.isEmpty) else { return nil }
        let points = held.map { $0.reduce(0) { $0 + Self.points($1) } }
        return Dictionary(uniqueKeysWithValues: zip(players, points))
    }

    public func isGameOver(_ scores: ScoreBoard) -> Bool {
        scores.players.contains { scores.total(for: $0) >= 100 }
    }

    static func isEight(_ card: Card) -> Bool {
        if case .standard(.eight, _) = card.face { true } else { false }
    }

    static func points(_ card: Card) -> Int {
        guard case .standard(let rank, _) = card.face else { return 0 }
        return rank == .eight ? 50 : min(rank.rawValue, 10)
    }
}
