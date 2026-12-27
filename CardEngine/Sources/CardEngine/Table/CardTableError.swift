/// A request the table cannot carry out. The table is unchanged when one is thrown.
///
/// These protect the cards themselves. Whether a move is allowed is up to the game rules.
public enum CardTableError: Error, Hashable, Sendable {
    case unknownZone(ZoneID)
    case unknownCard(Card.ID)
    case repeatedCard(Card.ID)
    case repeatedZone(ZoneID)
    case invalidPosition(Int)
    case notEnoughCards(ZoneID)
}
