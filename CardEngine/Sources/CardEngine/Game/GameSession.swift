/// A game being played. It asks the rules what is allowed, and keeps track of rounds,
/// points and everything that has happened.
public struct GameSession<Rules: GameRules>: Sendable {
    public let rules: Rules
    public private(set) var state: Rules.State
    public private(set) var log: [GameLogEntry<Rules.Action>]
    private let start: Rules.State
    private var randomSource: any RandomNumberGenerator & Sendable

    /// Starts a new game and deals the first round.
    ///
    /// - Parameter randomSource: The operating system's secure generator unless replaced,
    ///   which should only be done in tests and simulations.
    public init(
        rules: Rules,
        players: [PlayerID],
        randomSource: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator()
    ) throws {
        guard rules.playerCount.contains(players.count) else {
            throw GameError.wrongNumberOfPlayers(players.count)
        }
        guard Set(players).count == players.count else { throw GameError.repeatedPlayer }

        var generator = LoggedGenerator(source: randomSource)
        start = try Self.newRound(1, scores: ScoreBoard(players: players), rules: rules, using: &generator)
        state = start
        log = []
        self.rules = rules
        self.randomSource = generator.remainingSource
    }

    // MARK: Playing

    /// What a player can do now; empty between rounds and when the game is over.
    public func legalActions(for player: PlayerID) -> [Rules.Action] {
        state.phase == .playing ? rules.legalActions(for: player, in: state) : []
    }

    /// Carries out an action if the rules allow it, and scores the round if that ended it.
    public mutating func perform(_ action: Rules.Action, by player: PlayerID) throws {
        guard state.phase == .playing else { throw GameError.roundNotInProgress }
        guard state.scores.players.contains(player), rules.isLegal(action, by: player, in: state) else {
            throw GameError.illegalAction
        }
        try take(.action(action, by: player))
    }

    /// Deals the next round.
    public mutating func startNextRound() throws {
        guard state.phase == .roundOver else { throw GameError.roundNotOver }
        try take(.nextRound)
    }

    /// The winner, or winners if tied, once the game is over.
    public var winners: [PlayerID]? {
        state.phase == .gameOver ? state.scores.leaders(rules.winner) : nil
    }

    // MARK: Undoing

    /// Whether the last action can be taken back according to the rules.
    public var canUndo: Bool {
        guard case .action(let action, let player) = log.last?.step else { return false }
        return rules.canUndo(action, by: player, in: state)
    }

    public mutating func undo() throws {
        guard canUndo, let earlier = Self.replay(log.dropLast(), from: start, rules: rules) else {
            throw GameError.cannotUndo
        }
        state = earlier
        log.removeLast()
    }

    // MARK: Saving

    public var saved: SavedGame<Rules> {
        SavedGame(rulesID: rules.id, start: start, log: log, state: state)
    }

    /// Continues a saved game exactly where it was.
    ///
    /// If the rules have changed so that the log no longer leads to the saved position, the
    /// game still continues from there, but with an empty log and nothing to undo.
    public init(restoring saved: SavedGame<Rules>, rules: Rules) throws {
        guard saved.rulesID == rules.id else { throw GameError.savedByOtherRules(saved.rulesID) }
        let logIsValid = Self.replay(saved.log[...], from: saved.start, rules: rules) == saved.state
        self.rules = rules
        state = saved.state
        start = logIsValid ? saved.start : saved.state
        log = logIsValid ? saved.log : []
        randomSource = SystemRandomNumberGenerator()
    }

    // MARK: Steps

    private mutating func take(_ step: GameLogEntry<Rules.Action>.Step) throws {
        var generator = LoggedGenerator(source: randomSource)
        state = try Self.result(of: step, in: state, rules: rules, using: &generator)
        randomSource = generator.remainingSource
        log.append(GameLogEntry(step: step, randomNumbers: generator.used))
    }

    private static func result(
        of step: GameLogEntry<Rules.Action>.Step,
        in state: Rules.State,
        rules: Rules,
        using generator: inout LoggedGenerator
    ) throws -> Rules.State {
        switch step {
        case .nextRound:
            return try newRound(state.round + 1, scores: state.scores, rules: rules, using: &generator)
        case .action(let action, let player):
            var state = state
            try rules.perform(action, by: player, in: &state, using: &generator)
            if let points = rules.roundScores(in: state) {
                state.scores.add(points)
                state.phase = rules.isGameOver(state.scores) ? .gameOver : .roundOver
            }
            return state
        }
    }

    private static func newRound(
        _ round: Int,
        scores: ScoreBoard,
        rules: Rules,
        using generator: inout LoggedGenerator
    ) throws -> Rules.State {
        let setup = try rules.setUpRound(round, scores: scores, using: &generator)
        return GameState(
            table: setup.table,
            turns: setup.turns,
            details: setup.details,
            round: round,
            phase: .playing,
            scores: scores
        )
    }

    /// The position the steps lead to, or `nil` if they no longer fit the rules.
    private static func replay(
        _ steps: ArraySlice<GameLogEntry<Rules.Action>>,
        from start: Rules.State,
        rules: Rules
    ) -> Rules.State? {
        var state = start
        for entry in steps {
            var generator = LoggedGenerator(replaying: entry.randomNumbers)
            guard let next = try? result(of: entry.step, in: state, rules: rules, using: &generator),
                  generator.matchesReplay else { return nil }
            state = next
        }
        return state
    }
}
