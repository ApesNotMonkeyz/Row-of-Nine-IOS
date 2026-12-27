import CardLayout

// The functions the page calls. Each returns the address of UTF-8 text that ends with a
// zero byte and stays valid until the next call. The page runs on one thread.

nonisolated(unsafe) private var preview: Preview?
nonisolated(unsafe) private var output: UnsafeMutablePointer<CChar>?

private func respond(_ json: JSON) -> UnsafeMutablePointer<CChar>? {
    output?.deallocate()
    let bytes = json.text.utf8CString
    let buffer = UnsafeMutablePointer<CChar>.allocate(capacity: bytes.count)
    for (index, byte) in bytes.enumerated() {
        buffer[index] = byte
    }
    output = buffer
    return buffer
}

/// Changes the game if possible, and returns the position, or an error with the game unchanged.
private func change(_ body: (inout Preview) throws -> Void) -> UnsafeMutablePointer<CChar>? {
    guard var changed = preview else { return respond(.object(["error": .string("No game")])) }
    do {
        try body(&changed)
        preview = changed
        return respond(changed.json)
    } catch {
        return respond(.object(["error": .string("\(error)")]))
    }
}

@_expose(wasm, "newGame") @_cdecl("newGame")
func newGame(opponents: Int32) -> UnsafeMutablePointer<CChar>? {
    do {
        let game = try Preview(opponents: Int(opponents))
        preview = game
        return respond(game.json)
    } catch {
        return respond(.object(["error": .string("\(error)")]))
    }
}

@_expose(wasm, "act") @_cdecl("act")
func act(index: Int32) -> UnsafeMutablePointer<CChar>? {
    change { try $0.perform(actionAt: Int(index)) }
}

@_expose(wasm, "botAct") @_cdecl("botAct")
func botAct() -> UnsafeMutablePointer<CChar>? {
    change { try $0.letBotAct() }
}

@_expose(wasm, "nextRound") @_cdecl("nextRound")
func nextRound() -> UnsafeMutablePointer<CChar>? {
    change { try $0.startNextRound() }
}

@_expose(wasm, "fan") @_cdecl("fan")
func fan(
    count: Int32, cardWidth: Double, cardHeight: Double, maxWidth: Double, spacing: Double, curve: Double
) -> UnsafeMutablePointer<CChar>? {
    let layout = FanLayout(
        cardWidth: cardWidth,
        cardHeight: cardHeight,
        maxWidth: maxWidth,
        preferredSpacing: spacing,
        curveRadius: curve
    )
    return respond(Preview.fan(count: Int(count), layout: layout))
}
