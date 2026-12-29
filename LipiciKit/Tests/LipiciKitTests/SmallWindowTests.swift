import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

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

    /// A window that is open but fully transparent.
    private func makeWindow(content: some View = Text("Test")) -> SmallWindow {
        NSApplication.shared.setActivationPolicy(.accessory)
        let window = SmallWindow(title: "Test", content: NSHostingController(rootView: content))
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
