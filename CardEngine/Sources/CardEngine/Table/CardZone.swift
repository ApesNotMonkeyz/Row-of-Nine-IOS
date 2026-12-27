/// A place on the table that holds cards in order.
public struct CardZone: Identifiable, Hashable, Codable, Sendable {
    public let id: ZoneID
    public let arrangement: ZoneArrangement
    /// Whether the owner sees the zone's face-down cards: true for cards held by a player,
    /// false for cards that lie face down for everyone.
    public let ownerSeesFaceDownCards: Bool
    /// The cards from bottom to top, or from first to last.
    public internal(set) var cards: [TableCard] = []

    public init(id: ZoneID, arrangement: ZoneArrangement, ownerSeesFaceDownCards: Bool = false) {
        self.id = id
        self.arrangement = arrangement
        self.ownerSeesFaceDownCards = ownerSeesFaceDownCards
    }

    func isVisible(_ tableCard: TableCard, to viewer: PlayerID?) -> Bool {
        if tableCard.isFaceUp { return true }
        guard ownerSeesFaceDownCards, let owner = id.owner else { return false }
        return owner == viewer
    }
}
