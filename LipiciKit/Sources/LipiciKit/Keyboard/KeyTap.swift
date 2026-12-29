import CoreGraphics
import Foundation
import os

/// Watches the keyboard on its own thread, so that nothing in the app can delay typing (KEY-11).
@MainActor
final class KeyTap {
    /// What the keyboard asks for, in the order in which it happened.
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

    /// Returns false when macOS does not allow Lipici to see the keyboard.
    func start() async -> Bool {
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

    /// Removes the event tap. The keyboard then works as if Lipici were not there.
    func stop() {
        if let loop = runLoop.withLockUnchecked({ $0 }) { CFRunLoopStop(loop) }
    }

    /// Tells the keyboard thread that the list is on screen.
    /// Returns false when the user has already moved on and the list must not show.
    func listDidOpen(rowCount: Int) -> Bool {
        rules.withLock { $0.listDidOpen(rowCount: rowCount) }
    }

    /// Tells the keyboard thread that the list was closed by something other than a key.
    func listDidClose() {
        rules.withLock { $0.listDidClose() }
    }

    /// Sends ⌘V to the current app, with the key that the user pressed last for it.
    func sendPaste() {
        let key = rules.withLock { $0.pasteKey }
        for event in PasteKeystroke.events(key: key) {
            event.post(tap: .cgSessionEventTap)
        }
    }
}
