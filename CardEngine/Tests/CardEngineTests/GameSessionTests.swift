import CardBots
import CardEngine
import Foundation
import Testing

struct GameSessionTests {
    private let players = (1...3).map(PlayerID.init)

    private func newSession(seed: UInt64 = 1) throws -> GameSession<PracticeRules> {
        try GameSession(rules: PracticeRules(), players: players, randomSource: SeededGenerator(seed: seed))
    }

    private func playRound(_ session: inout GameSession<PracticeRules>) throws {
        while session.state.phase == .playing {
            try session.perform(.play(position: 0), by: session.state.turns.current)
        }
    }

    private func saveAndLoad(
        _ session: GameSession<PracticeRules>,
        rules: PracticeRules = PracticeRules()
    ) throws -> GameSession<PracticeRules> {
        let data = try JSONEncoder().encode(session.saved)
        let saved = try JSONDecoder().decode(SavedGame<PracticeRules>.self, from: data)
        return try GameSession(restoring: saved, rules: rules)
    }

    @Test func playsAWholeGame() throws {
        var session = try newSession()
        try playRound(&session)
        #expect(session.state.phase == .roundOver)
        #expect(session.winners == nil)
        let firstTable = session.state.table

        try session.startNextRound()
        #expect(session.state.round == 2)
        #expect(session.state.turns.current == players[1])
        #expect(session.state.table != firstTable)

        try playRound(&session)
        #expect(session.state.phase == .gameOver)
        #expect(session.state.scores.rounds.count == 2)
        let best = players.map(session.state.scores.total).max()
        let winners = try #require(session.winners)
        #expect(winners.isEmpty == false)
        #expect(winners.allSatisfy { session.state.scores.total(for: $0) == best })
    }

    @Test func refusesWhatIsNotAllowedAndStaysUnchanged() throws {
        var session = try newSession()
        let before = session.state
        #expect(throws: GameError.illegalAction) {
            try session.perform(.play(position: 0), by: players[1])
        }
        #expect(throws: GameError.illegalAction) {
            try session.perform(.play(position: 2), by: players[0])
        }
        #expect(throws: GameError.roundNotOver) { try session.startNextRound() }
        #expect(throws: GameError.cannotUndo) { try session.undo() }
        #expect(session.state == before)
        #expect(session.log.isEmpty)

        try playRound(&session)
        #expect(session.legalActions(for: session.state.turns.current).isEmpty)
        #expect(throws: GameError.roundNotInProgress) {
            try session.perform(.shuffleStock, by: session.state.turns.current)
        }
    }

    @Test(arguments: [0, 1, 5])
    func refusesTheWrongNumberOfPlayers(count: Int) {
        #expect(throws: GameError.wrongNumberOfPlayers(count)) {
            try GameSession(rules: PracticeRules(), players: (0..<count).map(PlayerID.init))
        }
    }

    @Test func refusesTheSamePlayerTwice() {
        #expect(throws: GameError.repeatedPlayer) {
            try GameSession(rules: PracticeRules(), players: [players[0], players[0]])
        }
    }

    @Test func undoGoesBackThroughShufflesAndScoring() throws {
        var session = try newSession()
        try session.perform(.shuffleStock, by: players[0])
        #expect(session.canUndo == false)
        var earlier: [PracticeRules.State] = []
        while session.state.phase == .playing {
            earlier.append(session.state)
            try session.perform(.play(position: 0), by: session.state.turns.current)
        }
        #expect(session.state.scores.rounds.count == 1)
        for state in earlier.reversed() {
            try session.undo()
            #expect(session.state == state)
        }
        #expect(session.log.count == 1)
    }

    @Test func aNewRoundCannotBeUndone() throws {
        var session = try newSession()
        try playRound(&session)
        try session.startNextRound()
        #expect(session.canUndo == false)
    }

    @Test func continuesASavedGameWithItsLog() throws {
        var session = try newSession()
        try playRound(&session)
        try session.startNextRound()
        try session.perform(.shuffleStock, by: players[1])
        try session.perform(.play(position: 1), by: players[1])

        var loaded = try saveAndLoad(session)
        #expect(loaded.state == session.state)
        #expect(loaded.log == session.log)

        try loaded.undo()
        try session.undo()
        #expect(loaded.state == session.state)
        try playRound(&loaded)
        #expect(loaded.state.phase == .gameOver)
    }

    @Test func aSavedGameSurvivesChangedRules() throws {
        var session = try newSession()
        try playRound(&session)
        var loaded = try saveAndLoad(session, rules: PracticeRules(pointsPerCard: 10))
        #expect(loaded.state == session.state)
        #expect(loaded.log.isEmpty)
        #expect(loaded.canUndo == false)
        try loaded.startNextRound()
        #expect(loaded.state.round == 2)
    }

    @Test func refusesAGameSavedByOtherRules() throws {
        let session = try newSession()
        #expect(throws: GameError.savedByOtherRules("practice")) {
            try saveAndLoad(session, rules: PracticeRules(id: "other"))
        }
    }

    @Test func aPlayersViewHidesTheOthersCards() throws {
        let session = try newSession()
        let view = session.state.snapshot(for: players[0])
        for zone in view.table.zones {
            let isOwn = zone.id == PracticeRules.held(players[0])
            #expect(zone.cards.allSatisfy { ($0 != .hidden) == isOwn })
        }
        #expect(view.turns == session.state.turns)
    }

    @Test func gamesAreRandomUnlessSeeded() throws {
        #expect(try newSession(seed: 5).state == newSession(seed: 5).state)
        let first = try GameSession(rules: PracticeRules(), players: players)
        let second = try GameSession(rules: PracticeRules(), players: players)
        #expect(first.state.table != second.state.table)
    }

    @Test func tiedPlayersShareTheLead() {
        let board = ScoreBoard(players: players)
        #expect(board.leaders(.highestTotal) == players)
        #expect(board.leaders(.lowestTotal) == players)
    }
}
