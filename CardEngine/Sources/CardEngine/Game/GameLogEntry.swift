/// One step in a game, with the random numbers it used so that it can be replayed exactly.
public struct GameLogEntry<Action: Hashable & Codable & Sendable>: Hashable, Codable, Sendable {
    public enum Step: Hashable, Codable, Sendable {
        case action(Action, by: PlayerID)
        case nextRound
    }

    public let step: Step
    let randomNumbers: [UInt64]
}
