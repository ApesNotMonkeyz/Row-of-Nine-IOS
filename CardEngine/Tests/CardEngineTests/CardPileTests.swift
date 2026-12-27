import CardEngine
import Foundation
import Testing

struct CardPileTests {
    @Test(arguments: [1, 2, 3, 10])
    func shufflingKeepsExactlyTheSameCards(deckCount: Int) {
        let configuration = DeckConfiguration(deckCount: deckCount, jokersPerDeck: 2)
        let pile = CardPile.shuffled(configuration)
        #expect(pile.cards.sorted { $0.id < $1.id } == configuration.makeCards())
    }

    @Test func everyRoundGetsANewOrder() {
        let configuration = DeckConfiguration(deckCount: 2)
        let rounds = (0..<1_000).map { _ in CardPile.shuffled(configuration) }
        #expect(Set(rounds).count == rounds.count)
    }

    @Test func drawsFromTheTopUntilEmpty() {
        let cards = Array(DeckConfiguration(deckCount: 1).makeCards().prefix(2))
        var pile = CardPile(cards: cards)
        #expect(pile.draw() == cards[1])
        #expect(pile.draw() == cards[0])
        #expect(pile.draw() == nil)
        #expect(pile.isEmpty)
    }

    @Test func dealsOneCardAtATimeFromTheTop() {
        var pile = CardPile(cards: DeckConfiguration(deckCount: 1).makeCards())
        let hands = pile.deal(hands: 3, cardsEach: 2)
        #expect(hands?.map { $0.map(\.id) } == [[51, 48], [50, 47], [49, 46]])
        #expect(pile.count == 46)
    }

    @Test func canDealTheWholePile() {
        var pile = CardPile.shuffled(DeckConfiguration(deckCount: 1))
        let hands = pile.deal(hands: 4, cardsEach: 13)
        #expect(Set(hands?.joined().map(\.id) ?? []).count == 52)
        #expect(pile.isEmpty)
    }

    @Test(arguments: [(6, 9), (Int.max, 2)])
    func refusesToDealMoreThanThePileHolds(hands: Int, cardsEach: Int) {
        var pile = CardPile.shuffled(DeckConfiguration(deckCount: 1))
        let before = pile
        #expect(pile.deal(hands: hands, cardsEach: cardsEach) == nil)
        #expect(pile == before)
    }

    @Test func survivesSavingAndLoading() throws {
        let pile = CardPile.shuffled(DeckConfiguration(deckCount: 2, jokersPerDeck: 2))
        let data = try JSONEncoder().encode(pile)
        #expect(try JSONDecoder().decode(CardPile.self, from: data) == pile)
    }
}
