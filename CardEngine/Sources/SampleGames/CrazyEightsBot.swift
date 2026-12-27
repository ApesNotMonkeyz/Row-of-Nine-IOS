import CardBots
import CardEngine

/// A simple opponent: gets rid of its most expensive card, saves eights for when nothing
/// else fits, and then chooses the suit it has most of.
public struct CrazyEightsBot: GameBot {
    public typealias Rules = CrazyEightsRules

    public init() {}

    public func chooseAction(
        from actions: [CrazyEightsRules.Action],
        for player: PlayerID,
        seeing game: GameSnapshot<CrazyEightsRules.Details>,
        using generator: inout some RandomNumberGenerator
    ) -> CrazyEightsRules.Action {
        let held = game.table.zones.first { $0.id == CrazyEightsRules.held(player) }
        let cards = (held?.cards ?? []).compactMap { seen -> Card? in
            if case .visible(let card, _) = seen { card } else { nil }
        }

        func value(_ action: CrazyEightsRules.Action) -> Int {
            switch action {
            case .play(let id, suit: nil):
                100 + (cards.first { $0.id == id }.map(CrazyEightsRules.points) ?? 0)
            case .play(_, let suit?):
                50 + cards.count {
                    if case .standard(let rank, suit) = $0.face { rank != .eight } else { false }
                }
            case .draw: 1
            case .pass: 0
            }
        }
        return actions.max { value($0) < value($1) } ?? actions[0]
    }
}
