#if canImport(WASILibc)
import WASILibc // Foundation would make the web preview's download much larger.
#else
import Foundation
#endif

/// Places cards in a slightly curved, overlapping row, the way cards are held.
///
/// The card centres lie on a large circle below the cards, and each card leans outwards
/// along it. The middle of the fan is at (0, 0), and the outer cards sit a little lower.
/// Cards move closer together as needed to stay within `maxWidth`.
public struct FanLayout: Hashable, Sendable {
    public var cardWidth: Double
    public var cardHeight: Double
    public var maxWidth: Double
    /// Distance between neighbouring card centres when there is room, as a share of the card width.
    public var preferredSpacing: Double
    /// Radius of the circle, as a multiple of the card height. Larger means flatter.
    public var curveRadius: Double
    /// Largest angle, in radians, between the first and last card.
    public var maxSpread: Double

    public init(
        cardWidth: Double,
        cardHeight: Double,
        maxWidth: Double,
        preferredSpacing: Double = 0.6,
        curveRadius: Double = 5,
        maxSpread: Double = .pi / 4
    ) {
        precondition(cardWidth > 0 && cardHeight > 0, "Cards must have a size")
        precondition(preferredSpacing > 0 && curveRadius > 0, "Spacing and radius must be positive")
        precondition((0...Double.pi).contains(maxSpread), "The spread must be between 0 and π")
        self.cardWidth = cardWidth
        self.cardHeight = cardHeight
        self.maxWidth = maxWidth
        self.preferredSpacing = preferredSpacing
        self.curveRadius = curveRadius
        self.maxSpread = maxSpread
    }

    /// Placements from left to right. Draw them in order, so each card overlaps the one before.
    public func placements(count: Int) -> [CardPlacement] {
        guard count > 0 else { return [] }
        let radius = curveRadius * cardHeight
        let preferredOuterAngle = preferredSpacing * cardWidth / radius * Double(count - 1) / 2
        let outerAngle = min(preferredOuterAngle, maxSpread / 2, widestAngle(radius: radius))

        return (0..<count).map { index in
            let share = count == 1 ? 0 : 2 * Double(index) / Double(count - 1) - 1
            let angle = share * outerAngle
            return CardPlacement(
                x: radius * sin(angle),
                y: radius * (1 - cos(angle)),
                rotation: angle
            )
        }
    }

    /// The largest angle for the outermost card that keeps its corners within `maxWidth`.
    ///
    /// A card at angle t reaches r·sin t + (h/2)·sin t + (w/2)·cos t from the middle.
    /// Written as a·sin t + b·cos t = c, this gives t = asin(c / √(a² + b²)) − atan(b / a).
    private func widestAngle(radius: Double) -> Double {
        let a = radius + cardHeight / 2
        let b = cardWidth / 2
        let c = maxWidth / 2
        guard c > b else { return 0 }
        return asin(min(1, c / hypot(a, b))) - atan2(b, a)
    }
}
