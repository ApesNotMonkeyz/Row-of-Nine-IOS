/// The game as one player sees it, without anyone else's hidden cards.
public struct GameSnapshot<Details: Hashable & Codable & Sendable>: Hashable, Codable, Sendable {
    public let table: TableSnapshot
    public let turns: TurnOrder
    public let details: Details
    public let round: Int
    public let phase: GamePhase
    public let scores: ScoreBoard
}

extension GameState {
    /// The game as seen by a player, or by an onlooker if `viewer` is `nil`.
    public func snapshot(for viewer: PlayerID?) -> GameSnapshot<Details> {
        GameSnapshot(
            table: table.snapshot(for: viewer),
            turns: turns,
            details: details,
            round: round,
            phase: phase,
            scores: scores
        )
    }
}
