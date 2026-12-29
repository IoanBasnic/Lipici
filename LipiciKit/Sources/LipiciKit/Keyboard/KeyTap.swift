import CoreGraphics
import Foundation
import os

/// Watches the keyboard on its own thread, so that nothing in the app can delay typing (KEY-11).
@MainActor
final class KeyTap: Keyboard {
    let commands: AsyncStream<KeyCommand>

    private let continuation: AsyncStream<KeyCommand>.Continuation
    private let rules = OSAllocatedUnfairLock(initialState: KeyRules())
    private let runLoop = OSAllocatedUnfairLock<CFRunLoop?>(uncheckedState: nil)
    private var isStarting = false

    init() {
        (commands, continuation) = AsyncStream.makeStream()
    }

    var isRunning: Bool {
        runLoop.withLockUnchecked { $0 != nil }
    }

    var opening: ListOpening {
        get { rules.withLock { $0.opening } }
        set { rules.withLock { $0.opening = newValue } }
    }

    var isNewestCopyListed: Bool {
        get { rules.withLock { $0.isNewestCopyListed } }
        set { rules.withLock { $0.isNewestCopyListed = newValue } }
    }

    func ensureRunning() async -> Bool {
        guard KeyboardAccess.isAllowed else {
            // An event tap without a permission can block the keyboard of the whole Mac (KEY-13).
            stop()
            return false
        }
        guard !isRunning else { return true }
        guard !isStarting else { return false }
        isStarting = true
        defer { isStarting = false }

        return await withCheckedContinuation { started in
            let thread = Thread { [rules, runLoop, continuation] in
                let loop = TapLoop(rules: rules) { continuation.yield($0) }
                guard loop.attach() else {
                    started.resume(returning: false)
                    return
                }
                runLoop.withLockUnchecked { $0 = CFRunLoopGetCurrent() }
                started.resume(returning: true)
                CFRunLoopRun()

                loop.detach()
                runLoop.withLockUnchecked { $0 = nil }
            }
            thread.name = "Lipici keyboard"
            thread.qualityOfService = .userInteractive
            thread.start()
        }
    }

    func stop() {
        if let loop = runLoop.withLockUnchecked({ $0 }) { CFRunLoopStop(loop) }
    }

    func listDidOpen(rowCount: Int) -> Bool {
        rules.withLock { $0.listDidOpen(rowCount: rowCount) }
    }

    func listDidClose() {
        rules.withLock { $0.listDidClose() }
    }

    /// Uses the key that the user pressed last for ⌘V, so it fits the keyboard layout.
    func sendPaste() {
        let key = rules.withLock { $0.pasteKey }
        for event in PasteKeystroke.events(key: key) {
            event.post(tap: .cgSessionEventTap)
        }
    }
}
