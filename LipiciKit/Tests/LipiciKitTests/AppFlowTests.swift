import AppKit
import Testing
@testable import LipiciKit

/// Plays through the whole app: keys, clipboard, history, list and paste.
@MainActor
@Suite("The whole flow", .oneAtATime)
struct AppFlowTests {
    @Test("LIST-6: hold ⌘V, press ↓ and Return, and the second item is pasted")
    func pasteWithArrows() async throws {
        let test = try await startedApp(copies: "Lunch with Ana", "Water the plants")
        try await test.openList()
        #expect(test.controller.list.model.rows.map(\.kind.line) == ["Water the plants", "Lunch with Ana"])

        test.keyboard.press(.downArrow)
        test.keyboard.press(.returnKey)
        try await waitUntil { test.keyboard.pastes == 1 }

        #expect(test.clipboardText == "Lunch with Ana")
        #expect(!test.controller.list.isOpen)
        #expect(test.texts == ["Lunch with Ana", "Water the plants"], "row 1 is on the clipboard")
    }

    @Test("LIST-17: after picking an older item, the chip is on row 2")
    func chipAfterPick() async throws {
        let test = try await startedApp(copies: "Lunch with Ana", "Water the plants")
        try await test.openList()
        #expect(test.controller.list.model.rows.map(\.isLatest) == [true, false])
        test.keyboard.press(.two)
        try await waitUntil { test.keyboard.pastes == 1 }

        try await test.openList()
        #expect(test.controller.list.model.rows.map(\.kind.line) == ["Lunch with Ana", "Water the plants"])
        #expect(test.controller.list.model.rows.map(\.isLatest) == [false, true])
    }

    @Test("LIST-7: a number key pastes its row at once")
    func pasteWithNumber() async throws {
        let test = try await startedApp(copies: "one", "two", "three")
        try await test.openList()
        test.keyboard.press(.three)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.clipboardText == "one")
    }

    @Test("LIST-10: row 1 is pasted without touching the clipboard")
    func pasteFirstRow() async throws {
        let test = try await startedApp(copies: "Lunch with Ana")
        let count = test.pasteboard.changeCount
        try await test.openList()
        test.keyboard.press(.returnKey)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.pasteboard.changeCount == count)
    }

    @Test("LIST-9: Esc closes the list and pastes nothing")
    func escape() async throws {
        let test = try await startedApp(copies: "Lunch with Ana")
        try await test.openList()
        test.keyboard.press(.escape)
        try await waitUntil { !test.controller.list.isOpen }
        #expect(test.keyboard.pastes == 0)
    }

    @Test("LIST-14: Return in an empty list closes it and pastes nothing")
    func emptyList() async throws {
        let test = try await startedApp()
        try await test.openList()
        test.keyboard.press(.returnKey)
        try await waitUntil { !test.controller.list.isOpen }
        #expect(test.keyboard.pastes == 0)
    }

    @Test("COPY-10: a copy with ⌘C keeps its source app after a quick switch")
    func sourceApp() async throws {
        let test = try await startedApp()
        test.keyboard.press(.c, .command)
        try await Task.sleep(for: .milliseconds(20))
        test.front = SourceApp(id: "example.browser", name: "Browser", url: nil)
        try await test.copy("Lunch with Ana")
        #expect(test.controller.history.items.first?.app.name == "Chat")

        try await test.copy("https://bakery.example")
        #expect(test.controller.history.items.first?.app.name == "Browser")
    }

    // MARK: The list first

    @Test("SET-4: with a press, ⌘V twice pastes the newest copy and leaves the clipboard alone")
    func pressTwice() async throws {
        let test = try await startedApp(copies: "Lunch with Ana", "Water the plants")
        test.controller.preferences.opening = .press
        let count = test.pasteboard.changeCount

        test.keyboard.press(.v, .command)
        try await waitUntil { test.controller.list.isOpen }
        #expect(test.keyboard.pastes == 0 && test.keyboard.directPastes == 0, "the list comes first")

        test.keyboard.press(.v, .command)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.pasteboard.changeCount == count)
        #expect(!test.controller.list.isOpen)
    }

    @Test("SET-4: keys that are faster than the list still count")
    func fasterThanTheList() async throws {
        let test = try await startedApp(copies: "one", "two", "three")
        test.controller.preferences.opening = .press
        // Nobody waits here, so the second ⌘V comes before the list is on the screen.
        test.keyboard.press(.v, .command)
        test.keyboard.press(.v, .command)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.clipboardText == "three")

        test.keyboard.press(.v, .command)
        test.keyboard.press(.downArrow)
        test.keyboard.press(.returnKey)
        try await waitUntil { test.keyboard.pastes == 2 }
        #expect(test.clipboardText == "two")
        #expect(!test.controller.list.isOpen)
    }

    @Test("SET-3: with a press, the list has a text that Lipici had not noticed yet")
    func pressRightAfterCopy() async throws {
        let test = try await lateApp()
        test.copyWithoutWaiting("Water the plants")
        test.keyboard.press(.v, .command)
        try await waitUntil { test.controller.list.isOpen }
        #expect(test.controller.list.model.rows.map(\.kind.line) == ["Water the plants", "Lunch with Ana"])
    }

    @Test("SET-5: with a press, a picture is pasted directly, also when Lipici had not noticed it yet")
    func pressWithPicture() async throws {
        let test = try await lateApp()
        test.pasteboard.clearContents()
        test.pasteboard.setData(Data([1, 2, 3]), forType: .png)
        test.keyboard.press(.v, .command)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(!test.controller.list.isOpen)
        #expect(test.pasteboard.data(forType: .png) != nil)

        // Now Lipici knows, so the key press of the person goes straight to the app.
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 1)
        try await test.openList()
    }

    @Test("SET-5: with a press, a private copy, a pause and an empty list do not get in the way of ⌘V")
    func pressWithoutListedCopy() async throws {
        let test = try await startedApp()
        test.controller.preferences.opening = .press
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 1, "nothing is copied yet")

        try await test.copy("Lunch with Ana")
        test.pasteboard.clearContents()
        test.pasteboard.setString("a password", forType: .string)
        test.pasteboard.setData(Data(), forType: .init("org.nspasteboard.ConcealedType"))
        try await waitUntil { !test.keyboard.isNewestCopyListed }
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 2, "the password")

        try await test.copy("Water the plants")
        test.controller.isPaused = true
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 3, "during a pause, nobody knows what is on the clipboard")

        test.controller.isPaused = false
        try await waitUntil { test.controller.isSaving }
        try await test.copy("Feed the cat")
        test.controller.clearHistory()
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 4, "the history is empty")
        #expect(!test.controller.list.isOpen)
    }

    @Test("SET-10: with a press, the list opens when somebody has emptied the clipboard")
    func pressWithEmptyClipboard() async throws {
        let test = try await lateApp()
        test.pasteboard.clearContents()
        test.keyboard.press(.v, .command)
        try await waitUntil { test.controller.list.isOpen }
        test.keyboard.press(.returnKey)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.clipboardText == "Lunch with Ana", "the copy is on the clipboard again")
    }

    @Test("SET-9: a change works at once, in both directions")
    func changeWorksAtOnce() async throws {
        let test = try await startedApp(copies: "Lunch with Ana")
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 1)

        test.controller.preferences.opening = .press
        test.keyboard.press(.v, .command)
        try await waitUntil { test.controller.list.isOpen }
        test.keyboard.press(.escape)
        try await waitUntil { !test.controller.list.isOpen }

        test.controller.preferences.opening = .hold
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 2)

        for number in 1...9 { try await test.copy("Text \(number)") }
        test.controller.preferences.listLength = 5
        #expect(test.texts == ["Text 9", "Text 8", "Text 7", "Text 6", "Text 5"])
    }

    private func startedApp(copies: String...) async throws -> TestApp {
        let test = TestApp()
        try await test.start()
        for text in copies { try await test.copy(text) }
        return test
    }

    /// An app with one copy that opens the list with a press, and looks at the clipboard only when it has to.
    private func lateApp() async throws -> TestApp {
        let test = TestApp(clipboardCheck: .milliseconds(150))
        try await test.start()
        test.controller.preferences.opening = .press
        try await test.copy("Lunch with Ana")
        return test
    }
}
