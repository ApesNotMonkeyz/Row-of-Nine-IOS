import CardEngine

/// Plays whole games between bots, and reports mistakes in the rules.
public struct GameSimulator<Rules: GameRules>: Sendable {
    public let rules: Rules
    /// One bot per seat. The seats are numbered from 1.
    public let bots: [any GameBot<Rules>]
    public let maxSteps: Int

    public init(rules: Rules, bots: [any GameBot<Rules>], maxSteps: Int = 50_000) {
        self.rules = rules
        self.bots = bots
        self.maxSteps = maxSteps
    }

    /// Plays one game to the end. The same seed always gives the same game.
    public func play(seed: UInt64) throws -> GameSession<Rules> {
        var generator = SeededGenerator(seed: seed)
        let players = bots.indices.map { PlayerID(rawValue: $0 + 1) }
        var session = try GameSession(
            rules: rules,
            players: players,
            randomSource: SeededGenerator(seed: generator.next())
        )
        var cardsAtStart = Self.cards(in: session)

        for step in 0..<maxSteps {
            switch session.state.phase {
            case .gameOver:
                return session
            case .roundOver:
                try session.startNextRound()
                cardsAtStart = Self.cards(in: session)
            case .playing:
                try act(in: &session, step: step, using: &generator)
                if session.state.phase != .playing, Self.cards(in: session) != cardsAtStart {
                    throw SimulationError.cardsChanged(round: session.state.round)
                }
            }
        }
        guard session.state.phase == .gameOver else { throw SimulationError.neverEnds }
        return session
    }

    private func act(
        in session: inout GameSession<Rules>,
        step: Int,
        using generator: inout SeededGenerator
    ) throws {
        for (player, bot) in zip(session.state.scores.players, bots) {
            let actions = session.legalActions(for: player)
            guard actions.isEmpty == false else { continue }
            let view = session.state.snapshot(for: player)
            let action = bot.chooseAction(from: actions, for: player, seeing: view, using: &generator)
            try session.perform(action, by: player)
            return
        }
        throw SimulationError.nobodyCanAct(round: session.state.round, step: step)
    }

    private static func cards(in session: GameSession<Rules>) -> [Card] {
        session.state.table.zones.flatMap(\.cards).map(\.card).sorted { $0.id < $1.id }
    }
}
