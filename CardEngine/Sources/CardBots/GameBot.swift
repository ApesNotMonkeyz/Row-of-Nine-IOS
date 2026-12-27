import CardEngine

/// A computer player. It gets the same view of the game as a person in its seat, so it
/// cannot cheat by looking at hidden cards.
public protocol GameBot<Rules>: Sendable {
    associatedtype Rules: GameRules

    /// Picks one of the legal actions, of which there is always at least one.
    func chooseAction(
        from actions: [Rules.Action],
        for player: PlayerID,
        seeing game: GameSnapshot<Rules.Details>,
        using generator: inout some RandomNumberGenerator
    ) -> Rules.Action
}
