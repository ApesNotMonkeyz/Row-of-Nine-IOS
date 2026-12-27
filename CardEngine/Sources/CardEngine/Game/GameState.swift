/// Everything about a game at one moment.
///
/// Rules change `table`, `turns` and `details`. The engine looks after the rest.
public struct GameState<Details: Hashable & Codable & Sendable>: Hashable, Codable, Sendable {
    public var table: CardTable
    public var turns: TurnOrder
    /// What a particular game needs to remember, such as the suit that must be followed.
    /// Every player can see it, so secrets must lie as hidden cards on the table instead.
    public var details: Details

    /// Counted from 1.
    public internal(set) var round: Int
    public internal(set) var phase: GamePhase
    public internal(set) var scores: ScoreBoard
}
