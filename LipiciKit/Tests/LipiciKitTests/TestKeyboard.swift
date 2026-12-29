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
        rules.answer(to: .press(key, modifiers)).commands.forEach { continuation.yield($0) }
        rules.answer(to: .release(key, modifiers)).commands.forEach { continuation.yield($0) }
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

extension LookAwayWatcher {
    /// Does not react to what you do on the Mac while the tests run.
    @MainActor
    static var forTests: LookAwayWatcher {
        LookAwayWatcher(notifications: NotificationCenter(), watchesClicks: false)
    }
}

/// Settings that are never written to disk.
final class MemoryDefaults: UserDefaults {
    private var values: [String: Bool] = [:]

    override func bool(forKey key: String) -> Bool { values[key] ?? false }
    override func set(_ value: Bool, forKey key: String) { values[key] = value }
}
