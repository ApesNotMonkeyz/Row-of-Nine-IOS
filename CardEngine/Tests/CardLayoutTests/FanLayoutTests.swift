import CardLayout
import Foundation
import Testing

struct FanLayoutTests {
    private let layout = FanLayout(cardWidth: 60, cardHeight: 84, maxWidth: 360)

    @Test func noCardsNeedNoPlaces() {
        #expect(layout.placements(count: 0).isEmpty)
    }

    @Test func aSingleCardStandsStraightInTheMiddle() throws {
        let place = try #require(layout.placements(count: 1).first)
        #expect(place.x == 0 && place.y == 0 && place.rotation == 0)
    }

    @Test(arguments: [2, 5, 9, 13, 30])
    func curvesEvenlyFromTheMiddle(count: Int) {
        let places = layout.placements(count: count)
        #expect(places.count == count)
        for (left, right) in zip(places, places.reversed()) {
            #expect(abs(left.x + right.x) < 1e-9)
            #expect(abs(left.y - right.y) < 1e-9)
            #expect(abs(left.rotation + right.rotation) < 1e-9)
        }
        for (left, right) in zip(places, places.dropFirst()) {
            #expect(left.x < right.x)
            #expect(left.rotation < right.rotation)
        }
        #expect(places[0].rotation < 0)
        #expect(places[0].y > 0)
    }

    @Test(arguments: [2, 9, 30, 100], [80.0, 200, 360, 1_000])
    func everyCornerStaysWithinTheWidth(count: Int, maxWidth: Double) {
        let layout = FanLayout(cardWidth: 60, cardHeight: 84, maxWidth: maxWidth)
        for place in layout.placements(count: count) {
            let reach = abs(place.x) + 30 * cos(place.rotation) + 42 * abs(sin(place.rotation))
            #expect(reach <= maxWidth / 2 + 1e-9)
        }
    }

    @Test func fewCardsKeepTheirPreferredSpacing() {
        let places = layout.placements(count: 3)
        #expect(abs(places[1].x - places[0].x - 36) < 0.1)
    }
}
