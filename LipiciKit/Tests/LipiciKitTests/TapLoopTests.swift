import CoreGraphics
import Foundation
import os
import Testing
@testable import LipiciKit

/// Feeds real macOS events to the loop, without an event tap and without a permission.
@Suite("Tap loop")
struct TapLoopTests {
    private let log = Log()
    private let loop: TapLoop

    init() {
        let log = log
        loop = TapLoop(rules: OSAllocatedUnfairLock(initialState: KeyRules())) { log.commands.append($0) }
    }

    @Test("KEY-2: a tap gives the app the original events, in the original order")
    func tap() throws {
        let down = try key(KeyCode.v, down: true, flags: .maskCommand)
        let up = try key(KeyCode.v, down: false, flags: .maskCommand)
        deliver(down)
        #expect(log.delivered.isEmpty)
        deliver(up)

        #expect(log.delivered.map(\.type) == [.keyDown, .keyUp])
        #expect(log.delivered.map(\.timestamp) == [down.timestamp, up.timestamp])
        #expect(log.delivered.allSatisfy { $0.flags.contains(.maskCommand) })
        #expect(log.commands.isEmpty)
    }

    @Test("KEY-3: after the hold time the list opens, and the app got nothing")
    func hold() throws {
        deliver(try key(KeyCode.v, down: true, flags: .maskCommand))
        let start = Date.now
        while log.commands.isEmpty, Date.now.timeIntervalSince(start) < 2 {
            CFRunLoopRunInMode(.defaultMode, 0.01, true)
        }
        let waited = Date.now.timeIntervalSince(start)

        #expect(log.commands == [.openList])
        #expect(log.delivered.isEmpty)
        #expect(waited > 0.2 && waited < 0.5, "the hold time was \(waited) s")

        deliver(try key(KeyCode.v, down: false, flags: .maskCommand))
        #expect(log.delivered.isEmpty)
    }

    @Test("KEY-3: a tap stops the timer")
    func tapStopsTimer() throws {
        deliver(try key(KeyCode.v, down: true, flags: .maskCommand))
        deliver(try key(KeyCode.v, down: false, flags: .maskCommand))
        CFRunLoopRunInMode(.defaultMode, KeyRules.holdTime + 0.1, false)
        #expect(log.commands.isEmpty)
    }

    @Test("KEY-5: a click during the wait arrives after the paste")
    func click() throws {
        deliver(try key(KeyCode.v, down: true, flags: .maskCommand))
        deliver(try #require(CGEvent(
            mouseEventSource: nil, mouseType: .leftMouseDown, mouseCursorPosition: .zero, mouseButton: .left
        )))
        #expect(log.delivered.map(\.type) == [.keyDown, .leftMouseDown])
    }

    @Test("KEY-14: Lipici's own ⌘V passes without being kept back")
    func ownPaste() throws {
        let events = PasteKeystroke.events(key: KeyCode.v)
        try #require(events.count == 2)
        events.forEach(deliver)

        #expect(log.delivered.map(\.type) == [.keyDown, .keyUp])
        #expect(events.allSatisfy { $0.flags.contains(.maskCommand) })
        #expect(events.allSatisfy { $0.getIntegerValueField(.keyboardEventKeycode) == Int64(KeyCode.v) })
    }

    @Test("KEY-15: the letter of a key is only read while ⌘ is down")
    func letterOnlyWithCommand() throws {
        let event = try key(0, down: true, flags: [])
        event.keyboardSetUnicodeString(stringLength: 1, unicodeString: Array("Q".utf16))
        #expect(KeyEvent(.keyDown, event)?.letter == nil)
        event.flags = .maskCommand
        #expect(KeyEvent(.keyDown, event)?.letter == "q")
    }

    @Test("SET-6: the sender of a key press is known")
    func sender() throws {
        let event = try key(KeyCode.v, down: true, flags: .maskCommand)
        event.setIntegerValueField(.eventSourceUnixProcessID, value: 0)
        #expect(KeyEvent(.keyDown, event)?.isFromApp == false)
        event.setIntegerValueField(.eventSourceUnixProcessID, value: 4711)
        #expect(KeyEvent(.keyDown, event)?.isFromApp == true)
    }

    @Test("Caps Lock, fn and the number pad do not count as modifiers")
    func ignoredFlags() {
        let flags: CGEventFlags = [.maskCommand, .maskAlphaShift, .maskSecondaryFn, .maskNumericPad, .maskNonCoalesced]
        #expect(KeyModifiers(flags) == .command)
    }

    @Test("Handling a key press takes far less than a millisecond")
    func speed() throws {
        let event = try key(0, down: true, flags: [])
        let time = ContinuousClock().measure {
            for _ in 1...10_000 { deliver(event, record: false) }
        }
        #expect(time / 10_000 < .microseconds(100))
    }

    @Test("KEY-11: a blocked main thread does not delay a key press")
    func busyMainThread() async throws {
        let mainThread = await BusyMainThread.start()
        deliver(try key(KeyCode.v, down: true, flags: .maskCommand))
        deliver(try key(KeyCode.v, down: false, flags: .maskCommand))
        #expect(log.delivered.count == 2)
        #expect(mainThread.isBusy, "the keys were handled in the meantime")
    }

    /// Plays the part of macOS: gives the event to the loop and records what the app would get.
    private func deliver(_ event: CGEvent) {
        deliver(event, record: true)
    }

    private func deliver(_ event: CGEvent, record: Bool) {
        let passes = loop.handle(event.type, event) { log.delivered.append($0) }
        if passes, record { log.delivered.append(event) }
    }

    private func key(_ code: UInt16, down: Bool, flags: CGEventFlags) throws -> CGEvent {
        let event = try #require(CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down))
        event.flags = flags
        return event
    }

    private final class Log {
        var delivered: [CGEvent] = []
        var commands: [KeyCommand] = []
    }
}
