extension Array {
    /// Shuffles with Fisher–Yates, which makes all n! orders equally likely.
    ///
    /// Position by position from the end, one of the cards not yet placed is chosen
    /// uniformly. That gives n × (n − 1) × … × 1 = n! equally likely sequences of
    /// choices, and each leads to a different order. `Int.random(in:using:)` rejects
    /// values that would cause modulo bias, so each choice really is uniform.
    ///
    /// The algorithm is written out here, rather than using `shuffle(using:)`, because the
    /// standard library does not promise to keep its algorithm between Swift versions.
    mutating func fairShuffle(using generator: inout some RandomNumberGenerator) {
        guard count > 1 else { return }
        for last in stride(from: count - 1, to: 0, by: -1) {
            swapAt(last, Int.random(in: 0...last, using: &generator))
        }
    }
}
