import CardEngine
import Testing

struct DeckConfigurationTests {
    @Test(arguments: [1, 2, 3, 4, 10], [0, 2, 3])
    func containsEveryFaceOncePerDeck(deckCount: Int, jokersPerDeck: Int) {
        let configuration = DeckConfiguration(deckCount: deckCount, jokersPerDeck: jokersPerDeck)
        let cards = configuration.makeCards()
        let copies = Dictionary(grouping: cards, by: \.face).mapValues(\.count)

        #expect(cards.count == deckCount * (52 + jokersPerDeck))
        #expect(configuration.cardCount == cards.count)
        #expect(copies.count == (jokersPerDeck == 0 ? 52 : 53))
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                #expect(copies[.standard(rank, suit)] == deckCount)
            }
        }
        #expect(copies[.joker, default: 0] == deckCount * jokersPerDeck)
    }

    @Test func everyCardHasItsOwnID() {
        let cards = DeckConfiguration(deckCount: 3, jokersPerDeck: 2).makeCards()
        #expect(Set(cards.map(\.id)).count == cards.count)
    }
}
