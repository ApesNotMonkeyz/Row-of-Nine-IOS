/// Names a place on the table, such as a shared draw pile or one player's cards.
public struct ZoneID: Hashable, Codable, Sendable {
    public let name: String
    /// The player the zone belongs to, or `nil` if it is shared.
    public let owner: PlayerID?

    public init(_ name: String, owner: PlayerID? = nil) {
        self.name = name
        self.owner = owner
    }
}
