import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

extension WindowTests {
    @MainActor
    @Suite("Small windows")
    struct SmallWindowTests {
        @Test("SET-1: a window closes with ⌘W, although Lipici has no File menu")
        func commandW() throws {
            let window = makeWindow()
            // macOS asks the window first whether it knows a shortcut.
            #expect(window.performKeyEquivalent(with: try key("w", code: 13, .command, in: window)))
            #expect(!window.isVisible)
            #expect(!window.performKeyEquivalent(with: try key("w", code: 13, [.command, .shift], in: window)))
        }

        @Test("SET-1: a window closes with Esc, with and without the focus in a text field")
        func escape() async throws {
            for window in [makeWindow(), makeWindow(content: SettingsView(preferences: Preferences(defaults: MemoryDefaults())))] {
                window.sendEvent(try key("\u{1b}", code: 53, [], in: window))
                try await waitUntil { !window.isVisible }
            }
        }

        @Test("SET-1: a window is made again after it was closed, and only once while it is open")
        func opener() {
            var made = 0
            let opener = WindowOpener { [self] in
                made += 1
                return makeWindow()
            }
            opener.open()
            opener.open()
            #expect(made == 1)
            opener.close()
            opener.open()
            #expect(made == 2)
            opener.close()
        }

        @Test("SET-1: a window opens in the middle of the screen")
        func position() async throws {
            let window = makeWindow(content: SettingsView(preferences: Preferences(defaults: MemoryDefaults())))
            let opener = WindowOpener { window }
            opener.open()
            // SwiftUI may still change something after the first look.
            try await Task.sleep(for: .milliseconds(100))
            let screen = try #require(window.screen ?? NSScreen.main)
            #expect(abs(window.frame.midX - screen.visibleFrame.midX) <= 1)
            #expect(window.frame.minY > screen.visibleFrame.minY && window.frame.maxY < screen.visibleFrame.maxY)
            #expect(window.frame.width >= 440 && window.frame.height > 200)
            opener.close()
        }

        @Test("SET-2: a click on a card chooses it, although the window can be moved by its background")
        func clickOnCard() async throws {
            let preferences = Preferences(defaults: MemoryDefaults())
            let window = makeWindow(content: SettingsView(preferences: preferences))
            defer { window.close() }
            try await Task.sleep(for: .milliseconds(100))

            // The middle of the second card, and then of the first one. Both are near the top of the window.
            try await click(CGPoint(x: 200, y: window.frame.height - 181), in: window)
            try await waitUntil { preferences.opening == .press }
            try await click(CGPoint(x: 200, y: window.frame.height - 97), in: window)
            try await waitUntil { preferences.opening == .hold }
        }

        private func click(_ point: CGPoint, in window: NSWindow) async throws {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                window.sendEvent(try #require(NSEvent.mouseEvent(
                    with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
                )))
                try await Task.sleep(for: .milliseconds(50))
            }
        }

        /// A window that is open but fully transparent.
        private func makeWindow(content: some View = Text("Test")) -> SmallWindow {
            NSApplication.shared.setActivationPolicy(.accessory)
            let window = SmallWindow(title: { "Test" }, content: NSHostingController(rootView: content))
            window.alphaValue = 0
            window.orderFrontRegardless()
            return window
        }

        private func key(
            _ characters: String, code: UInt16, _ modifiers: NSEvent.ModifierFlags, in window: NSWindow
        ) throws -> NSEvent {
            try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: modifiers, timestamp: 0, windowNumber: window.windowNumber,
                context: nil, characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: code
            ))
        }
    }
}
