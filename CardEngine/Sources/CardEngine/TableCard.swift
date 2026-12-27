/// A card lying on the table, face up or face down.
public struct TableCard: Hashable, Codable, Sendable {
    public let card: Card
    public internal(set) var isFaceUp: Bool
}
