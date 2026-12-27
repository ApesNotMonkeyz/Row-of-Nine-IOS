/// An ordered, face-down pile to draw from.
public struct CardPile: Hashable, Codable, Sendable {
    /// The cards from bottom to top; the last element is drawn first.
    public private(set) var cards: [Card]

    /// Makes a pile in exactly the given order, without shuffling.
    public init(cards: [Card]) {
        self.cards = cards
    }

    /// Makes a full, freshly shuffled pile for a new round.
    ///
    /// Randomness comes from the operating system's cryptographically secure generator.
    public static func shuffled(_ configuration: DeckConfiguration) -> CardPile {
        var generator = SystemRandomNumberGenerator()
        return shuffled(configuration, using: &generator)
    }

    /// Makes a shuffled pile with a chosen generator, so that tests can be repeatable.
    public static func shuffled(
        _ configuration: DeckConfiguration,
        using generator: inout some RandomNumberGenerator
    ) -> CardPile {
        var pile = CardPile(cards: configuration.makeCards())
        pile.shuffle(using: &generator)
        return pile
    }

    public var count: Int { cards.count }
    public var isEmpty: Bool { cards.isEmpty }

    /// Shuffles the cards that are left in the pile.
    public mutating func shuffle() {
        var generator = SystemRandomNumberGenerator()
        shuffle(using: &generator)
    }

    public mutating func shuffle(using generator: inout some RandomNumberGenerator) {
        cards.fairShuffle(using: &generator)
    }

    /// Takes the top card, or returns `nil` if the pile is empty.
    public mutating func draw() -> Card? {
        cards.popLast()
    }

    /// Deals one card at a time to each hand in turn, as at a table.
    ///
    /// Returns `nil`, and leaves the pile untouched, if there are not enough cards.
    public mutating func deal(hands: Int, cardsEach: Int) -> [[Card]]? {
        precondition(hands >= 0 && cardsEach >= 0, "Cannot deal a negative number of cards")
        let (needed, overflow) = hands.multipliedReportingOverflow(by: cardsEach)
        guard overflow == false, needed <= cards.count else { return nil }

        let dealt = Array(cards.suffix(needed).reversed())
        cards.removeLast(needed)
        return (0..<hands).map { hand in
            (0..<cardsEach).map { round in dealt[round * hands + hand] }
        }
    }
}
