import Foundation
@testable import LipiciKit

/// A keyboard that only exists in the tests. It follows the real key rules and never types anything.
@MainActor
final class TestKeyboard: Keyboard {
    let commands: AsyncStream<KeyCommand>
    private let continuation: AsyncStream<KeyCommand>.Continuation
    private var rules = KeyRules()

    var isAllowed = true
    private(set) var isRunning = false
    /// How often Lipici sent ⌘V.
    private(set) var pastes = 0
    /// How often the ⌘V of the person reached the app.
    private(set) var directPastes = 0

    var opening: ListOpening {
        get { rules.opening }
        set { rules.opening = newValue }
    }

    var isNewestCopyListed: Bool {
        get { rules.isNewestCopyListed }
        set { rules.isNewestCopyListed = newValue }
    }

    init() {
        (commands, continuation) = AsyncStream.makeStream()
    }

    func ensureRunning() async -> Bool {
        isRunning = isAllowed
        return isRunning
    }

    func stop() { isRunning = false }
    func listDidOpen(rowCount: Int) -> Bool { rules.listDidOpen(rowCount: rowCount) }
    func listDidClose() { rules.listDidClose() }
    func sendPaste() { pastes += 1 }

    // MARK: What a person does

    func press(_ key: TestKey, _ modifiers: KeyModifiers = []) {
        for event in [KeyEvent.press(key, modifiers), .release(key, modifiers)] {
            let answer = rules.answer(to: event)
            if answer.delivery == .sendKeptThenPass { directPastes += 1 }
            answer.commands.forEach { continuation.yield($0) }
        }
    }

    func holdPaste() {
        _ = rules.answer(to: .press(.v, .command))
        rules.holdTimeIsUp().forEach { continuation.yield($0) }
        _ = rules.answer(to: .release(.v, .command))
    }

    func losePermission() {
        isAllowed = false
        isRunning = false
        continuation.yield(.keyboardLost)
    }
}

/// Settings that are never written to disk.
final class MemoryDefaults: UserDefaults {
    private var values: [String: Any] = [:]

    override func object(forKey key: String) -> Any? { values[key] }
    override func string(forKey key: String) -> String? { values[key] as? String }
    override func bool(forKey key: String) -> Bool { values[key] as? Bool ?? false }
    override func set(_ value: Any?, forKey key: String) { values[key] = value }
    override func set(_ value: Int, forKey key: String) { values[key] = value }
    override func set(_ value: Bool, forKey key: String) { values[key] = value }
}
