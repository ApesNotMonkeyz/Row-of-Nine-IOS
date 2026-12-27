/// All the cards in a game and where they lie.
///
/// Cards can only be moved, turned and shuffled through these methods. They never add,
/// copy or remove a card, so every card is always in exactly one zone.
public struct CardTable: Hashable, Sendable {
    public private(set) var zones: [CardZone]

    /// Sets the table with all cards face down in one zone, in the given order.
    public init(zones: [CardZone], cards: [Card], in start: ZoneID) throws(CardTableError) {
        self.zones = zones
        for index in self.zones.indices {
            self.zones[index].cards = []
        }
        let startIndex = try zoneIndex(start)
        self.zones[startIndex].cards = cards.map { TableCard(card: $0, isFaceUp: false) }
        try checkIntegrity()
    }

    public func zone(_ id: ZoneID) throws(CardTableError) -> CardZone {
        zones[try zoneIndex(id)]
    }

    // MARK: Moving

    /// Moves cards from wherever they lie, keeping the order given; with `.top`, the last
    /// one ends up on top. Moving within a zone rearranges it.
    ///
    /// - Parameter faceUp: Which way the cards lie afterwards, or `nil` to leave them as they are.
    public mutating func move(
        _ cardIDs: [Card.ID],
        to destination: ZoneID,
        at position: ZonePosition = .top,
        faceUp: Bool? = nil
    ) throws(CardTableError) {
        let target = try zoneIndex(destination)
        var moving: [TableCard] = []
        var seen: Set<Card.ID> = []
        for id in cardIDs {
            guard seen.insert(id).inserted else { throw .repeatedCard(id) }
            let place = try location(of: id)
            var tableCard = zones[place.zone].cards[place.card]
            tableCard.isFaceUp = faceUp ?? tableCard.isFaceUp
            moving.append(tableCard)
        }

        let remaining = zones[target].cards.count { seen.contains($0.card.id) == false }
        let insertion = switch position {
        case .top: remaining
        case .bottom: 0
        case .index(let index): index
        }
        guard (0...remaining).contains(insertion) else { throw .invalidPosition(insertion) }

        for index in zones.indices {
            zones[index].cards.removeAll { seen.contains($0.card.id) }
        }
        zones[target].cards.insert(contentsOf: moving, at: insertion)
    }

    /// Moves cards from the top of one zone to the top of another, one at a time. The order
    /// is therefore reversed, as when a discard pile is turned over to be used again.
    public mutating func moveTop(
        _ count: Int = 1,
        from source: ZoneID,
        to destination: ZoneID,
        faceUp: Bool? = nil
    ) throws(CardTableError) {
        precondition(count >= 0, "Cannot move a negative number of cards")
        let cards = zones[try zoneIndex(source)].cards
        guard count <= cards.count else { throw .notEnoughCards(source) }
        try move(cards.suffix(count).reversed().map(\.card.id), to: destination, faceUp: faceUp)
    }

    /// Deals from the top of a zone, one card at a time to each destination in turn.
    public mutating func deal(
        cardsEach: Int,
        from source: ZoneID,
        to destinations: [ZoneID],
        faceUp: Bool = false
    ) throws(CardTableError) {
        precondition(cardsEach >= 0, "Cannot deal a negative number of cards")
        let available = zones[try zoneIndex(source)].cards.count
        let (needed, overflow) = cardsEach.multipliedReportingOverflow(by: destinations.count)
        guard overflow == false, needed <= available else { throw .notEnoughCards(source) }

        var dealt = self
        for _ in 0..<cardsEach {
            for destination in destinations {
                try dealt.moveTop(from: source, to: destination, faceUp: faceUp)
            }
        }
        self = dealt
    }

    /// Lets two cards change places, for example a drawn card and one in a grid. Each card
    /// stays the way up it was.
    public mutating func swap(_ first: Card.ID, _ second: Card.ID) throws(CardTableError) {
        let a = try location(of: first)
        let b = try location(of: second)
        let firstCard = zones[a.zone].cards[a.card]
        zones[a.zone].cards[a.card] = zones[b.zone].cards[b.card]
        zones[b.zone].cards[b.card] = firstCard
    }

    // MARK: Turning and shuffling

    public mutating func turn(_ cardID: Card.ID, faceUp: Bool) throws(CardTableError) {
        let place = try location(of: cardID)
        zones[place.zone].cards[place.card].isFaceUp = faceUp
    }

    /// Shuffles one zone with the operating system's secure generator.
    public mutating func shuffle(_ id: ZoneID) throws(CardTableError) {
        var generator = SystemRandomNumberGenerator()
        try shuffle(id, using: &generator)
    }

    public mutating func shuffle(
        _ id: ZoneID,
        using generator: inout some RandomNumberGenerator
    ) throws(CardTableError) {
        zones[try zoneIndex(id)].cards.fairShuffle(using: &generator)
    }

    // MARK: Lookup

    private func zoneIndex(_ id: ZoneID) throws(CardTableError) -> Int {
        guard let index = zones.firstIndex(where: { $0.id == id }) else { throw .unknownZone(id) }
        return index
    }

    private func location(of id: Card.ID) throws(CardTableError) -> (zone: Int, card: Int) {
        for (zoneIndex, zone) in zones.enumerated() {
            if let cardIndex = zone.cards.firstIndex(where: { $0.card.id == id }) {
                return (zoneIndex, cardIndex)
            }
        }
        throw .unknownCard(id)
    }

    private func checkIntegrity() throws(CardTableError) {
        var zoneIDs: Set<ZoneID> = []
        var cardIDs: Set<Card.ID> = []
        for zone in zones {
            guard zoneIDs.insert(zone.id).inserted else { throw .repeatedZone(zone.id) }
            for tableCard in zone.cards {
                guard cardIDs.insert(tableCard.card.id).inserted else {
                    throw .repeatedCard(tableCard.card.id)
                }
            }
        }
    }
}

extension CardTable: Codable {
    private enum CodingKeys: CodingKey {
        case zones
    }

    /// Loads a saved table, and refuses one where a card or zone occurs twice.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        zones = try container.decode([CardZone].self, forKey: .zones)
        try checkIntegrity()
    }
}
