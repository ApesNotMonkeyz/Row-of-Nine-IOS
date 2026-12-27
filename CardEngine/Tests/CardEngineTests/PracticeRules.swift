import CardEngine

/// A tiny made-up game that exercises the engine. Each player holds two cards and plays one
/// per turn; the ranks are their points. The game lasts two rounds.
struct PracticeRules: GameRules {
    enum Action: Hashable, Codable {
        case play(position: Int)
        case shuffleStock
    }

    struct Details: Hashable, Codable {
        var cardsPlayed = 0
    }

    static let stock = ZoneID("stock")
    static func held(_ player: PlayerID) -> ZoneID { ZoneID("held", owner: player) }
    static func played(_ player: PlayerID) -> ZoneID { ZoneID("played", owner: player) }

    var id = "practice"
    var pointsPerCard = 0
    let playerCount = 2...4
    let winner = ScoreBoard.Winner.highestTotal

    func setUpRound(
        _ round: Int,
        scores: ScoreBoard,
        using generator: inout some RandomNumberGenerator
    ) throws -> RoundSetup<Details> {
        let players = scores.players
        let zones = [CardZone(id: Self.stock, arrangement: .pile)] + players.flatMap { player in
            [
                CardZone(id: Self.held(player), arrangement: .fan, ownerSeesFaceDownCards: true),
                CardZone(id: Self.played(player), arrangement: .row)
            ]
        }
        let cards = DeckConfiguration(deckCount: 2).makeCards()
        var table = try CardTable(zones: zones, cards: cards, in: Self.stock)
        try table.shuffle(Self.stock, using: &generator)
        try table.deal(cardsEach: 2, from: Self.stock, to: players.map(Self.held))
        let first = players[(round - 1) % players.count]
        return RoundSetup(table: table, turns: TurnOrder(players: players, first: first), details: Details())
    }

    func legalActions(for player: PlayerID, in state: State) -> [Action] {
        guard player == state.turns.current, let held = try? state.table.zone(Self.held(player)) else {
            return []
        }
        return held.cards.indices.map { .play(position: $0) } + [.shuffleStock]
    }

    func perform(
        _ action: Action,
        by player: PlayerID,
        in state: inout State,
        using generator: inout some RandomNumberGenerator
    ) throws {
        switch action {
        case .shuffleStock:
            try state.table.shuffle(Self.stock, using: &generator)
        case .play(let position):
            let card = try state.table.zone(Self.held(player)).cards[position].card
            try state.table.move([card.id], to: Self.played(player), faceUp: true)
            state.details.cardsPlayed += 1
            state.turns.advance()
        }
    }

    func roundScores(in state: State) -> [PlayerID: Int]? {
        let players = state.turns.players
        guard state.details.cardsPlayed == players.count * 2 else { return nil }
        return Dictionary(uniqueKeysWithValues: players.map { player in
            let cards = (try? state.table.zone(Self.played(player)).cards) ?? []
            let points = cards.reduce(0) { sum, tableCard in
                guard case .standard(let rank, _) = tableCard.card.face else { return sum }
                return sum + rank.rawValue + pointsPerCard
            }
            return (player, points)
        })
    }

    func isGameOver(_ scores: ScoreBoard) -> Bool {
        scores.rounds.count == 2
    }

    func canUndo(_ action: Action, by player: PlayerID, in state: State) -> Bool {
        action != .shuffleStock
    }
}
