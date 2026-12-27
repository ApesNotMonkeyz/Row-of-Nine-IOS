/// The rules of one card game. This is the only thing a new game has to supply.
///
/// All randomness must come from the generator passed in, so that a game can be replayed.
public protocol GameRules: Sendable {
    /// Something a player can do. Refer to cards the player cannot see by their position,
    /// never by `Card.id`, which would reveal them.
    associatedtype Action: Hashable, Codable, Sendable
    associatedtype Details: Hashable, Codable, Sendable
    typealias State = GameState<Details>

    /// Identifies the game in saved files. Change it if old saves can no longer be used.
    var id: String { get }
    var playerCount: ClosedRange<Int> { get }
    var winner: ScoreBoard.Winner { get }

    /// Shuffles and deals a new round. `scores` holds the rounds already played.
    func setUpRound(
        _ round: Int,
        scores: ScoreBoard,
        using generator: inout some RandomNumberGenerator
    ) throws -> RoundSetup<Details>

    /// What a player can do now; empty if it is not their turn. Several players may have
    /// actions at once, in games where that is allowed.
    func legalActions(for player: PlayerID, in state: State) -> [Action]

    /// Whether an action is allowed. The default looks in `legalActions`; supply your own if
    /// there are too many combinations to list.
    func isLegal(_ action: Action, by player: PlayerID, in state: State) -> Bool

    /// Carries out a legal action, including passing the turn on.
    func perform(
        _ action: Action,
        by player: PlayerID,
        in state: inout State,
        using generator: inout some RandomNumberGenerator
    ) throws

    /// Each player's points if the round is finished, otherwise `nil`.
    func roundScores(in state: State) -> [PlayerID: Int]?

    /// Whether the game ends with the round just scored.
    func isGameOver(_ scores: ScoreBoard) -> Bool

    /// Whether an action may be taken back. `state` is as it was after the action.
    /// The default is no, since taking back a drawn card would be cheating.
    func canUndo(_ action: Action, by player: PlayerID, in state: State) -> Bool
}

extension GameRules {
    public func isLegal(_ action: Action, by player: PlayerID, in state: State) -> Bool {
        legalActions(for: player, in: state).contains(action)
    }

    public func canUndo(_ action: Action, by player: PlayerID, in state: State) -> Bool {
        false
    }
}
