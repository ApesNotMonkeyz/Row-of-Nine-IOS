/// The table as one player sees it. Hidden cards carry no face and no id, so a snapshot
/// can be shown on, or sent to, that player's device without giving anything away.
public struct TableSnapshot: Hashable, Codable, Sendable {
    public struct Zone: Identifiable, Hashable, Codable, Sendable {
        public let id: ZoneID
        public let arrangement: ZoneArrangement
        /// The cards in order.
        public let cards: [SeenCard]
    }

    public enum SeenCard: Hashable, Codable, Sendable {
        case hidden
        /// `isFaceUp` is false when only the viewer can see the card.
        case visible(Card, isFaceUp: Bool)
    }

    public let zones: [Zone]
}

extension CardTable {
    /// The table as seen by a player, or by an onlooker if `viewer` is `nil`.
    public func snapshot(for viewer: PlayerID?) -> TableSnapshot {
        TableSnapshot(zones: zones.map { zone in
            TableSnapshot.Zone(
                id: zone.id,
                arrangement: zone.arrangement,
                cards: zone.cards.map { tableCard in
                    zone.isVisible(tableCard, to: viewer)
                        ? .visible(tableCard.card, isFaceUp: tableCard.isFaceUp)
                        : .hidden
                }
            )
        })
    }
}
