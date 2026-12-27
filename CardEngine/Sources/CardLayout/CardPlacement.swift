/// Where to draw a card: its centre relative to the middle of the layout, with y pointing
/// down, and its clockwise rotation about that centre in radians.
public struct CardPlacement: Hashable, Sendable {
    public let x: Double
    public let y: Double
    public let rotation: Double
}
