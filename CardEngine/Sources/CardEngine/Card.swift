/// One physical card.
///
/// With several decks in play the same face occurs more than once, so `id` tells the
/// copies apart. Compare `face` to ask whether two cards look the same.
///
/// `id` follows from the unshuffled order, so it reveals the face. Never send the `id`
/// of a face-down card to an opponent.
public struct Card: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let face: CardFace

    public init(id: Int, face: CardFace) {
        self.id = id
        self.face = face
    }
}
