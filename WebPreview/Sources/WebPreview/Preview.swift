import CardBots
import CardEngine
import CardLayout
import SampleGames

/// A game of Crazy Eights between the person at the screen, in seat 1, and bots.
///
/// The page only ever gets what the person may see, exactly as the app will.
struct Preview {
    typealias Rules = CrazyEightsRules

    static let person = PlayerID(rawValue: 1)
    private var session: GameSession<Rules>

    init(opponents: Int) throws {
        session = try GameSession(rules: Rules(), players: (1...opponents + 1).map(PlayerID.init))
    }

    mutating func perform(actionAt index: Int) throws {
        let actions = session.legalActions(for: Self.person)
        guard actions.indices.contains(index) else { throw GameError.illegalAction }
        try session.perform(actions[index], by: Self.person)
    }

    mutating func letBotAct() throws {
        let player = session.state.turns.current
        let actions = session.legalActions(for: player)
        guard player != Self.person, actions.isEmpty == false else { throw GameError.illegalAction }
        var generator = SystemRandomNumberGenerator()
        let action = CrazyEightsBot().chooseAction(
            from: actions,
            for: player,
            seeing: session.state.snapshot(for: player),
            using: &generator
        )
        try session.perform(action, by: player)
    }

    mutating func startNextRound() throws {
        try session.startNextRound()
    }

    // MARK: What the page gets

    var json: JSON {
        let game = session.state.snapshot(for: Self.person)
        return .object([
            "phase": .string("\(game.phase)"),
            "round": .int(game.round),
            "current": .int(game.turns.current.rawValue),
            "chosenSuit": game.details.chosenSuit.map { .string($0.rawValue) } ?? .null,
            "drawn": .int(game.details.drawnThisTurn),
            "last": lastAction,
            "actions": .array(session.legalActions(for: Self.person).map(Self.json)),
            "zones": .array(game.table.zones.map(Self.json)),
            "players": .array(game.scores.players.map { player in
                .object([
                    "id": .int(player.rawValue),
                    "total": .int(game.scores.total(for: player)),
                    "lastRound": game.scores.rounds.last?[player].map(JSON.int) ?? .null
                ])
            }),
            "winners": session.winners.map { .array($0.map { .int($0.rawValue) }) } ?? .null
        ])
    }

    /// What happened last. Which card someone drew is not included.
    private var lastAction: JSON {
        guard case .action(let action, let player)? = session.log.last?.step else { return .null }
        return .object(["by": .int(player.rawValue), "action": Self.json(action)])
    }

    private static func json(_ action: Rules.Action) -> JSON {
        switch action {
        case .play(let card, let suit):
            .object([
                "type": .string("play"),
                "card": .int(card),
                "suit": suit.map { .string($0.rawValue) } ?? .null
            ])
        case .draw: .object(["type": .string("draw")])
        case .pass: .object(["type": .string("pass")])
        }
    }

    private static func json(_ zone: TableSnapshot.Zone) -> JSON {
        .object([
            "name": .string(zone.id.name),
            "owner": zone.id.owner.map { .int($0.rawValue) } ?? .null,
            "cards": .array(zone.cards.map { seen in
                guard case .visible(let card, _) = seen,
                      case .standard(let rank, let suit) = card.face else { return .null }
                return .object([
                    "id": .int(card.id),
                    "rank": .int(rank.rawValue),
                    "suit": .string(suit.rawValue)
                ])
            })
        ])
    }

    static func fan(count: Int, layout: FanLayout) -> JSON {
        .array(layout.placements(count: count).map {
            .array([.number($0.x), .number($0.y), .number($0.rotation)])
        })
    }
}
