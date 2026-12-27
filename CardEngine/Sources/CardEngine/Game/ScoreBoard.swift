/// The points each player got in each finished round.
public struct ScoreBoard: Hashable, Codable, Sendable {
    /// Which end of the table wins.
    public enum Winner: Hashable, Codable, Sendable {
        case highestTotal, lowestTotal
    }

    public let players: [PlayerID]
    public private(set) var rounds: [[PlayerID: Int]] = []

    public init(players: [PlayerID]) {
        self.players = players
    }

    public func total(for player: PlayerID) -> Int {
        rounds.reduce(0) { $0 + $1[player, default: 0] }
    }

    /// The players in the lead; more than one if they are tied.
    public func leaders(_ winner: Winner) -> [PlayerID] {
        let totals = players.map(total)
        let best = winner == .highestTotal ? totals.max() : totals.min()
        return zip(players, totals).filter { $0.1 == best }.map(\.0)
    }

    mutating func add(_ round: [PlayerID: Int]) {
        rounds.append(round)
    }
}
