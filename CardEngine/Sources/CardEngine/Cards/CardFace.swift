/// What is printed on a card.
public enum CardFace: Hashable, Codable, Sendable {
    case standard(Rank, Suit)
    case joker
}
