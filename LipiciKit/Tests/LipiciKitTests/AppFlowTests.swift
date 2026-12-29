import AppKit
import Testing
@testable import LipiciKit

/// Plays through the whole app: keys, clipboard, history, list and paste.
@MainActor
@Suite("The whole flow", .serialized)
final class AppFlowTests {
    private let pasteboard = NSPasteboard.withUniqueName()
    private let keyboard = TestKeyboard()
    private let screen = Screen()
    private let defaults = MemoryDefaults()
    private let app: AppController

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
        let screen = screen
        app = AppController(
            keyboard: keyboard,
            clipboard: Clipboard(name: pasteboard.name),
            sources: SourceTracker(frontmostApp: { screen.front }),
            setup: SetupRecord(defaults: defaults),
            lookAway: .forTests
        )
        app.list.panel.alphaValue = 0
        app.start()
        app.finishSetup()
    }

    isolated deinit {
        app.stop()
        pasteboard.releaseGlobally()
    }

    @Test("LIST-6: hold ⌘V, press ↓ and Return, and the second item is pasted")
    func pasteWithArrows() async throws {
        try await copy("Lunch with Ana")
        try await copy("Water the plants")
        try await openList()
        #expect(app.list.model.rows.map(\.kind.line) == ["Water the plants", "Lunch with Ana"])

        keyboard.press(.downArrow)
        keyboard.press(.returnKey)
        try await waitUntil { keyboard.pastes == 1 }

        #expect(pasteboard.string(forType: .string) == "Lunch with Ana")
        #expect(!app.list.isOpen)
        #expect(app.history.items.map(\.copy.text) == ["Lunch with Ana", "Water the plants"], "row 1 is on the clipboard")
    }

    @Test("LIST-17: after picking an older item, the chip is on row 2")
    func chipAfterPick() async throws {
        try await copy("Lunch with Ana")
        try await copy("Water the plants")
        try await openList()
        #expect(app.list.model.rows.map(\.isLatest) == [true, false])
        keyboard.press(.two)
        try await waitUntil { keyboard.pastes == 1 }

        try await openList()
        #expect(app.list.model.rows.map(\.kind.line) == ["Lunch with Ana", "Water the plants"])
        #expect(app.list.model.rows.map(\.isLatest) == [false, true])
    }

    @Test("LIST-7: a number key pastes its row at once")
    func pasteWithNumber() async throws {
        for text in ["one", "two", "three"] { try await copy(text) }
        try await openList()
        keyboard.press(.three)
        try await waitUntil { keyboard.pastes == 1 }
        #expect(pasteboard.string(forType: .string) == "one")
    }

    @Test("LIST-10: row 1 is pasted without touching the clipboard")
    func pasteFirstRow() async throws {
        try await copy("Lunch with Ana")
        let count = pasteboard.changeCount
        try await openList()
        keyboard.press(.returnKey)
        try await waitUntil { keyboard.pastes == 1 }
        #expect(pasteboard.changeCount == count)
    }

    @Test("LIST-9: Esc closes the list and pastes nothing")
    func escape() async throws {
        try await copy("Lunch with Ana")
        try await openList()
        keyboard.press(.escape)
        try await waitUntil { !app.list.isOpen }
        #expect(keyboard.pastes == 0)
    }

    @Test("LIST-14: Return in an empty list closes it and pastes nothing")
    func emptyList() async throws {
        try await openList()
        keyboard.press(.returnKey)
        try await waitUntil { !app.list.isOpen }
        #expect(keyboard.pastes == 0)
    }

    @Test("COPY-10: a copy with ⌘C keeps its source app after a quick switch")
    func sourceApp() async throws {
        keyboard.press(.c, .command)
        try await Task.sleep(for: .milliseconds(20))
        screen.front = SourceApp(id: "example.browser", name: "Browser", url: nil)
        try await copy("Lunch with Ana")
        #expect(app.history.items.first?.app.name == "Chat")

        try await copy("https://bakery.example")
        #expect(app.history.items.first?.app.name == "Browser")
    }

    /// Stands in for the real screen.
    private final class Screen {
        var front = SourceApp(id: "example.chat", name: "Chat", url: nil)
    }

    private func copy(_ text: String) async throws {
        try await waitUntil { app.isSaving }
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        try await waitUntil { app.history.items.first?.copy.text == text }
    }

    private func openList() async throws {
        keyboard.holdPaste()
        try await waitUntil { app.list.isOpen }
    }
}
