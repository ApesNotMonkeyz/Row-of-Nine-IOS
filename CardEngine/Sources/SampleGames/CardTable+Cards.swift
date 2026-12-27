import CardEngine

extension CardTable {
    /// The cards in a zone that the rules themselves have set up, so it is always there.
    func cards(in id: ZoneID) -> [TableCard] {
        guard let zone = zones.first(where: { $0.id == id }) else {
            preconditionFailure("The rules did not set up \(id)")
        }
        return zone.cards
    }
}
