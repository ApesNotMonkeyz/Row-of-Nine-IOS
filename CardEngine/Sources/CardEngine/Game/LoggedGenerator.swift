/// Hands out random numbers and remembers them, or hands out remembered ones again.
struct LoggedGenerator: RandomNumberGenerator {
    private var source: any RandomNumberGenerator & Sendable
    private let replay: [UInt64]?
    private(set) var used: [UInt64] = []

    init(source: any RandomNumberGenerator & Sendable) {
        self.source = source
        replay = nil
    }

    init(replaying numbers: [UInt64]) {
        source = SystemRandomNumberGenerator()
        replay = numbers
    }

    /// Whether a replay used exactly the numbers that were remembered.
    var matchesReplay: Bool {
        replay == nil || replay == used
    }

    var remainingSource: any RandomNumberGenerator & Sendable { source }

    mutating func next() -> UInt64 {
        // If a replay asks for too many numbers, it gets fresh ones and no longer matches.
        let number = if let replay, used.count < replay.count {
            replay[used.count]
        } else {
            source.next()
        }
        used.append(number)
        return number
    }
}
