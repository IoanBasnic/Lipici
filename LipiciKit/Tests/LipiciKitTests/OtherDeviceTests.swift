import AppKit
import Testing
@testable import LipiciKit

/// Copies on another device, from the first news to the paste.
@MainActor
@Suite("Other devices", .oneAtATime)
struct OtherDeviceTests {
    private let test = TestApp()
    private var rows: [ListRow] { test.controller.list.model.rows }

    @Test("DEV-1: a text from another device is in the list, with its formatting")
    func arrives() async throws {
        try await start(copies: "Lunch with Ana")
        try await test.copyOnOtherDevice()
        test.otherDevice.deliver("Water the plants", [.html: Data("<b>Water</b> the plants".utf8)])
        try await waitUntil { test.texts == ["Water the plants", "Lunch with Ana"] }

        try await test.openList()
        test.keyboard.press(.returnKey)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.clipboardText == "Water the plants", "from now on, it is on this Mac")
        #expect(test.pasteboard.data(forType: .html) == Data("<b>Water</b> the plants".utf8))
    }

    @Test("DEV-2: the row does not name the app that is in front on this Mac")
    func label() async throws {
        try await start()
        try await test.copyOnOtherDevice()
        let source = try #require(test.controller.history.items.first?.app)
        #expect(source == .otherDevice)
        #expect(source.name(in: .english) == "Another device")

        let looks = AppLooks()
        #expect(looks.look(for: .otherDevice).color != looks.look(for: .unknown).color)
        #expect(looks.look(for: .otherDevice).icon != looks.look(for: .unknown).icon)
    }

    @Test("DEV-3: the row is there before the text, and it is the newest copy")
    func onItsWay() async throws {
        try await start(copies: "Lunch with Ana")
        try await test.copyOnOtherDevice()
        try await test.openList()
        #expect(rows.map(\.kind) == [.onItsWay, .text("Lunch with Ana")])
        #expect(rows.map(\.isLatest) == [true, false])
        #expect(rows[0].spokenText == "On its way…, Another device, just now, latest")
    }

    @Test("DEV-4: while a text is on its way, another item can be pasted")
    func pasteInTheMeantime() async throws {
        try await start(copies: "Lunch with Ana")
        try await test.copyOnOtherDevice()
        try await test.openList()
        test.keyboard.press(.two)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.clipboardText == "Lunch with Ana")
        #expect(test.otherDevice.isAsked, "the other device has still not answered")
        #expect(test.controller.history.items.count == 1, "nobody can get the other text any more")

        test.otherDevice.deliver("too late")
        try await Task.sleep(for: .milliseconds(40))
        #expect(test.texts == ["Lunch with Ana"])
    }

    @Test("DEV-4: while a text is on its way, a new copy is saved")
    func copyInTheMeantime() async throws {
        try await start()
        try await test.copyOnOtherDevice()
        try await test.copy("Water the plants")
        #expect(test.otherDevice.isAsked)
        #expect(test.texts == ["Water the plants"])
        test.otherDevice.deliver("too late")
        try await Task.sleep(for: .milliseconds(40))
        #expect(test.texts == ["Water the plants"])
        #expect(test.keyboard.isNewestCopyListed)
    }

    @Test("DEV-5: picking a row that is on its way sends ⌘V and leaves the clipboard alone")
    func pickOnItsWay() async throws {
        try await start(copies: "Lunch with Ana")
        try await test.copyOnOtherDevice()
        let count = test.pasteboard.changeCount
        try await test.openList()
        test.keyboard.press(.returnKey)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.pasteboard.changeCount == count, "macOS pastes the text as soon as it has it")

        test.otherDevice.deliver("Water the plants")
        try await waitUntil { test.texts == ["Water the plants", "Lunch with Ana"] }
    }

    @Test("DEV-6: a text that never arrives leaves the list, and the chip goes back")
    func neverArrives() async throws {
        try await start(copies: "Lunch with Ana")
        try await test.copyOnOtherDevice()
        test.otherDevice.fail()
        try await waitUntil { test.controller.history.items.count == 1 }
        #expect(test.texts == ["Lunch with Ana"])
        #expect(test.controller.history.latestID == test.controller.history.items[0].id)
        #expect(!test.keyboard.isNewestCopyListed, "⌘V would paste something that is not in the list")
    }

    @Test("DEV-6: a text that takes too long leaves the list, and one that was in time stays")
    func takesTooLong() async throws {
        let test = TestApp(fetchLimit: .milliseconds(150))
        try await test.start()
        try await test.copyOnOtherDevice()
        test.otherDevice.deliver("in time")
        try await waitUntil { test.texts == ["in time"] }
        try await Task.sleep(for: .milliseconds(250))
        #expect(test.texts == ["in time"])

        try await test.copyOnOtherDevice()
        try await waitUntil { test.controller.history.items.count == 1 }
        test.otherDevice.deliver("too late")
        try await Task.sleep(for: .milliseconds(40))
        #expect(test.texts == ["in time"])
    }

    @Test("DEV-7: a text that arrives is filled into the open list, and no row moves")
    func fillsOpenList() async throws {
        try await start(copies: "Lunch with Ana", "Water the plants", "Feed the cat")
        try await test.copyOnOtherDevice()
        try await test.openList()
        test.keyboard.press(.downArrow)
        try await waitUntil { test.controller.list.model.selection == 1 }

        // The same text is already in row 3. That row must stay too, until the list closes.
        test.otherDevice.deliver("Water the plants")
        try await waitUntil { rows[0].kind == .text("Water the plants") }
        #expect(rows.map(\.kind.line) == ["Water the plants", "Feed the cat", "Water the plants", "Lunch with Ana"])
        #expect(test.controller.list.model.selection == 1)
        #expect(test.texts == ["Water the plants", "Feed the cat", "Lunch with Ana"])
    }

    @Test("DEV-8: a photo from another device is not fetched")
    func photo() async throws {
        try await start(copies: "Lunch with Ana")
        test.pasteboard.announce([.init("public.jpeg"), .fileURL])
        try await waitUntil { !test.keyboard.isNewestCopyListed }
        #expect(!test.otherDevice.isAsked && test.otherDevice.askedTypes.isEmpty)
        #expect(test.texts == ["Lunch with Ana"])
    }

    @Test("DEV-9: with the switch off, nothing is fetched, and ⌘V pastes directly")
    func switchedOff() async throws {
        try await start(copies: "Lunch with Ana")
        test.controller.preferences.savesOtherDevices = false
        test.controller.preferences.opening = .press
        test.pasteboard.announce()
        try await waitUntil { !test.keyboard.isNewestCopyListed }
        #expect(!test.otherDevice.isAsked && test.otherDevice.askedTypes.isEmpty)
        #expect(test.texts == ["Lunch with Ana"])
        test.keyboard.press(.v, .command)
        #expect(test.keyboard.directPastes == 1)
    }

    @Test("DEV-10: a pause removes the row, and nothing arrives during it or after it")
    func pause() async throws {
        try await start(copies: "Lunch with Ana")
        try await test.copyOnOtherDevice()
        test.controller.isPaused = true
        #expect(test.controller.history.items.count == 1)
        test.otherDevice.deliver("too late")
        try await Task.sleep(for: .milliseconds(40))
        test.controller.isPaused = false
        try await waitUntil { test.controller.isSaving }
        #expect(test.texts == ["Lunch with Ana"])
    }

    @Test("DEV-10: Clear History forgets a text that is on its way")
    func clear() async throws {
        try await start()
        try await test.copyOnOtherDevice()
        test.controller.clearHistory()
        test.otherDevice.deliver("too late")
        try await Task.sleep(for: .milliseconds(40))
        #expect(test.controller.history.items.isEmpty)
    }

    @Test("SET-4: with a press, ⌘V twice also pastes a text that is on its way")
    func pressTwice() async throws {
        try await start(copies: "Lunch with Ana")
        test.controller.preferences.opening = .press
        try await test.copyOnOtherDevice()
        test.keyboard.press(.v, .command)
        test.keyboard.press(.v, .command)
        try await waitUntil { test.keyboard.pastes == 1 }
        #expect(test.clipboardText == "still on the other device", "macOS gets the text itself")
    }

    // MARK: The way to the other device

    @Test("DEV-1: the content is read from the clipboard, and only what somebody asks for")
    func reads() async {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        pasteboard.setString("Ce mai faci, Ană?", forType: .string)
        pasteboard.setString("<b>Ce</b> mai faci, Ană?", forType: .html)
        pasteboard.setData(Data([1, 2, 3]), forType: .png)

        let content = await OtherDevice(clipboard: pasteboard.name).read([.string, .html, .rtf])
        #expect(content == [.string: Data("Ce mai faci, Ană?".utf8), .html: Data("<b>Ce</b> mai faci, Ană?".utf8)])
    }

    @Test("DEV-1: several texts at once become several lines, as macOS does it")
    func severalTexts() async {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        pasteboard.writeObjects(["flour" as NSString, "butter" as NSString])
        let content = await OtherDevice(clipboard: pasteboard.name).read([.string])
        #expect(content == [.string: Data("flour\nbutter".utf8)])
        #expect(pasteboard.string(forType: .string) == "flour\nbutter")
    }

    @Test("DEV-6: an empty clipboard gives nothing")
    func readsNothing() async {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        #expect(await OtherDevice(clipboard: pasteboard.name).read([.string]).isEmpty)
    }

    private func start(copies: String...) async throws {
        try await test.start()
        for text in copies { try await test.copy(text) }
    }
}
