/// How a round begins: the cards dealt, who starts, and the game's own details.
public struct RoundSetup<Details: Hashable & Codable & Sendable>: Sendable {
    public var table: CardTable
    public var turns: TurnOrder
    public var details: Details

    public init(table: CardTable, turns: TurnOrder, details: Details) {
        self.table = table
        self.turns = turns
        self.details = details
    }
}
