public enum GamePhase: Hashable, Codable, Sendable {
    case playing
    /// The round has been scored, and the next one can start.
    case roundOver
    case gameOver
}
