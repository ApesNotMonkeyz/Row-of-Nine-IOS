/// A request the game cannot carry out. The game is unchanged when one is thrown.
public enum GameError: Error, Hashable, Sendable {
    case wrongNumberOfPlayers(Int)
    case repeatedPlayer
    case illegalAction
    case roundNotInProgress
    case roundNotOver
    case cannotUndo
    /// The saved game belongs to other rules, given by their `id`.
    case savedByOtherRules(String)
}
