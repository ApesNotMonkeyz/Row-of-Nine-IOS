import CardBots
import CardEngine
import SampleGames
import Testing

/// Plays thousands of games. The simulator throws if a game gets stuck, never ends or
/// changes the cards. Seeds are fixed, so a failure can be repeated.
struct SimulationTests {
    /// Each batch is a separate test case, so that they run side by side.
    private static let batches = 0..<10

    private func seeds(_ batch: Int, count: Int) -> Range<UInt64> {
        UInt64(batch * count)..<UInt64((batch + 1) * count)
    }

    /// Checks that a finished game can be saved, loaded and replayed to the same position.
    private func expectReplays<Rules: GameRules>(_ session: GameSession<Rules>) throws {
        let restored = try GameSession(restoring: session.saved, rules: session.rules)
        #expect(restored.state == session.state)
        #expect(restored.log == session.log)
    }

    @Test(arguments: batches)
    func warAlwaysFinishes(batch: Int) throws {
        let simulator = GameSimulator(rules: WarRules(), bots: [RandomBot(), RandomBot()])
        for seed in seeds(batch, count: 100) {
            let session = try simulator.play(seed: seed)
            if seed.isMultiple(of: 50) { try expectReplays(session) }
        }
    }

    @Test(arguments: 2...7, batches)
    func crazyEightsAlwaysFinishes(playerCount: Int, batch: Int) throws {
        let bots = Array(repeating: RandomBot<CrazyEightsRules>(), count: playerCount)
        let simulator = GameSimulator(rules: CrazyEightsRules(), bots: bots)
        for seed in seeds(batch, count: 20) {
            let session = try simulator.play(seed: seed)
            if seed.isMultiple(of: 20) { try expectReplays(session) }
        }
    }

    @Test func aThinkingBotBeatsARandomOne() throws {
        let simulator = GameSimulator(rules: CrazyEightsRules(), bots: [RandomBot(), CrazyEightsBot()])
        let wins = try (0..<200).count { seed in
            try simulator.play(seed: UInt64(seed)).winners == [PlayerID(rawValue: 2)]
        }
        #expect(wins > 150)
    }

    @Test func theSameSeedGivesTheSameGame() throws {
        let simulator = GameSimulator(rules: CrazyEightsRules(), bots: [RandomBot(), RandomBot()])
        #expect(try simulator.play(seed: 7).log == simulator.play(seed: 7).log)
        #expect(try simulator.play(seed: 7).log != simulator.play(seed: 8).log)
    }

    @Test func reportsAGameThatDoesNotEnd() {
        let simulator = GameSimulator(rules: WarRules(), bots: [RandomBot(), RandomBot()], maxSteps: 10)
        #expect(throws: SimulationError.neverEnds) { try simulator.play(seed: 1) }
    }
}
