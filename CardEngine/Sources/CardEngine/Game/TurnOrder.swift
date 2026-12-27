/// The players in seating order, and whose turn it is.
public struct TurnOrder: Hashable, Codable, Sendable {
    public let players: [PlayerID]
    public private(set) var current: PlayerID
    public private(set) var isReversed = false

    /// - Parameter first: Who starts, or `nil` for the first in the list.
    public init(players: [PlayerID], first: PlayerID? = nil) {
        precondition(players.isEmpty == false, "There must be someone to take a turn")
        precondition(Set(players).count == players.count, "A player can only have one seat")
        self.players = players
        current = first ?? players[0]
        precondition(players.contains(current), "The first player must have a seat")
    }

    /// Who is next, passing over the players given. If everyone else is passed over, the
    /// turn stays where it is.
    public func next(skipping skipped: Set<PlayerID> = []) -> PlayerID {
        guard let seat = players.firstIndex(of: current) else { return current }
        let step = isReversed ? players.count - 1 : 1
        for distance in 1..<max(players.count, 2) {
            let candidate = players[(seat + distance * step) % players.count]
            if skipped.contains(candidate) == false { return candidate }
        }
        return current
    }

    public mutating func advance(skipping skipped: Set<PlayerID> = []) {
        current = next(skipping: skipped)
    }

    /// Gives the turn to a particular player, for example the winner of a trick.
    public mutating func give(to player: PlayerID) {
        precondition(players.contains(player), "The player must have a seat")
        current = player
    }

    public mutating func reverse() {
        isReversed.toggle()
    }
}
