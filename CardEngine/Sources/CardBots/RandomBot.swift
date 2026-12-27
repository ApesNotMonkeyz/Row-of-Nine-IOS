import CardEngine

/// Picks any legal action. It plays badly, but tries everything the rules allow, which
/// makes it good at finding mistakes in them.
public struct RandomBot<Rules: GameRules>: GameBot {
    public init() {}

    public func chooseAction(
        from actions: [Rules.Action],
        for player: PlayerID,
        seeing game: GameSnapshot<Rules.Details>,
        using generator: inout some RandomNumberGenerator
    ) -> Rules.Action {
        actions[Int.random(in: actions.indices, using: &generator)]
    }
}
