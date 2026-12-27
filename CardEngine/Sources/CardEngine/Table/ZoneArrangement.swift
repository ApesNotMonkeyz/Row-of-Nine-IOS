/// How the cards in a zone lie. This tells the app what to draw; it does not affect moves.
public enum ZoneArrangement: Hashable, Codable, Sendable {
    /// On top of each other.
    case pile
    /// Side by side in a straight line.
    case row
    /// In a slightly curved, overlapping row, the way cards are held.
    case fan
    /// In rows with the given number of columns.
    case grid(columns: Int)
}
