import CardBots
import CardEngine
import Testing

/// Chi-square tests of the shuffle. The seed is fixed, so the results are repeatable.
struct ShuffleFairnessTests {
    /// The statistic has mean `degrees` and variance `2 * degrees`; five standard
    /// deviations is far beyond what a fair shuffle gives.
    private func isPlausible(_ chiSquare: Double, degrees: Double) -> Bool {
        abs(chiSquare - degrees) < 5 * (2 * degrees).squareRoot()
    }

    @Test func allOrdersOfFourCardsAreEquallyLikely() {
        var generator = SeededGenerator(seed: 9)
        let cards = Array(DeckConfiguration(deckCount: 1).makeCards().prefix(4))
        let shuffles = 240_000
        var counts: [[Int]: Int] = [:]

        for _ in 0..<shuffles {
            var pile = CardPile(cards: cards)
            pile.shuffle(using: &generator)
            counts[pile.cards.map(\.id), default: 0] += 1
        }

        let expected = Double(shuffles) / 24
        let chiSquare = counts.values.reduce(0.0) { sum, count in
            sum + (Double(count) - expected) * (Double(count) - expected) / expected
        }
        #expect(counts.count == 24)
        #expect(isPlausible(chiSquare, degrees: 23))
    }

    @Test(arguments: [1, 2, 3])
    func everyCardIsEquallyLikelyInEveryPosition(deckCount: Int) {
        var generator = SeededGenerator(seed: UInt64(deckCount))
        let configuration = DeckConfiguration(deckCount: deckCount)
        let size = configuration.cardCount
        let shuffles = size * 50
        var counts = Array(repeating: 0, count: size * size)

        for _ in 0..<shuffles {
            let pile = CardPile.shuffled(configuration, using: &generator)
            for (position, card) in pile.cards.enumerated() {
                counts[card.id * size + position] += 1
            }
        }

        let expected = Double(shuffles) / Double(size)
        let chiSquare = counts.reduce(0.0) { sum, count in
            sum + (Double(count) - expected) * (Double(count) - expected) / expected
        }
        // Every row and column has a fixed sum, which leaves (size - 1)² degrees of freedom.
        // For a permutation matrix the statistic is scaled by size / (size - 1).
        let scaled = chiSquare * Double(size - 1) / Double(size)
        let degrees = Double((size - 1) * (size - 1))
        #expect(isPlausible(scaled, degrees: degrees))
    }
}
