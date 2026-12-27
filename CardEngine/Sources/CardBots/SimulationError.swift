import CardEngine

/// A mistake in a game's rules, found by playing it.
public enum SimulationError: Error, Hashable, Sendable {
    /// The round is not over, but nobody can do anything.
    case nobodyCanAct(round: Int, step: Int)
    /// The game did not end within the number of steps allowed.
    case neverEnds
    /// A round ended with other cards than it began with.
    case cardsChanged(round: Int)
}
