/// Where in a zone cards are placed.
public enum ZonePosition: Hashable, Codable, Sendable {
    case top
    case bottom
    /// Before the card with this index, counted after the moved cards have been lifted.
    case index(Int)
}
