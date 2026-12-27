/// A card's rank. The raw value gives the order only; points and whether the ace
/// is high or low belong to the game rules.
public enum Rank: Int, CaseIterable, Codable, Sendable {
    case ace = 1
    case two, three, four, five, six, seven, eight, nine, ten
    case jack, queen, king
}
