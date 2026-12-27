import CardEngine
import Testing

struct TurnOrderTests {
    private let players = (1...4).map(PlayerID.init)

    @Test func goesRoundTheTableAndBackAgain() {
        var turns = TurnOrder(players: players, first: players[3])
        turns.advance()
        #expect(turns.current == players[0])
        turns.reverse()
        turns.advance()
        #expect(turns.current == players[3])
        turns.advance()
        #expect(turns.current == players[2])
    }

    @Test func passesOverPlayers() {
        var turns = TurnOrder(players: players)
        turns.advance(skipping: [players[1], players[2]])
        #expect(turns.current == players[3])
        turns.advance(skipping: Set(players.dropLast()))
        #expect(turns.current == players[3])
    }

    @Test func canBeGivenAwayOrPlayedAlone() {
        var turns = TurnOrder(players: players)
        turns.give(to: players[2])
        #expect(turns.current == players[2])
        #expect(TurnOrder(players: [players[0]]).next() == players[0])
    }
}
