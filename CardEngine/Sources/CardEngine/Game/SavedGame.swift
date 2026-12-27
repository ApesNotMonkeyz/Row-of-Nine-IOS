/// A game ready to be written to disk. It holds every hidden card, so do not send it to players.
public struct SavedGame<Rules: GameRules>: Codable, Sendable {
    let rulesID: String
    let start: Rules.State
    let log: [GameLogEntry<Rules.Action>]
    let state: Rules.State
}
