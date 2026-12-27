/// Which cards a game is played with: any number of 52-card decks, with optional jokers.
public struct DeckConfiguration: Hashable, Sendable {
    public let deckCount: Int
    public let jokersPerDeck: Int

    public init(deckCount: Int, jokersPerDeck: Int = 0) {
        precondition(deckCount >= 1, "A game needs at least one deck")
        precondition(jokersPerDeck >= 0, "The number of jokers cannot be negative")
        self.deckCount = deckCount
        self.jokersPerDeck = jokersPerDeck
    }

    public var cardCount: Int {
        deckCount * (Suit.allCases.count * Rank.allCases.count + jokersPerDeck)
    }

    /// Every card in a fixed, unshuffled order, with ids from 0 up to `cardCount`.
    public func makeCards() -> [Card] {
        let standardFaces = Suit.allCases.flatMap { suit in
            Rank.allCases.map { rank in CardFace.standard(rank, suit) }
        }
        let oneDeck = standardFaces + Array(repeating: .joker, count: jokersPerDeck)

        return (0..<deckCount)
            .flatMap { _ in oneDeck }
            .enumerated()
            .map { Card(id: $0.offset, face: $0.element) }
    }
}
