import AppKit
import Testing
@testable import LipiciKit

/// Every test has its own private clipboard. The clipboard of the Mac is never touched.
@Suite("Clipboard", .oneAtATime)
final class ClipboardTests {
    private let pasteboard = NSPasteboard.withUniqueName()
    private let clipboard: Clipboard

    init() {
        clipboard = Clipboard(name: pasteboard.name)
    }

    deinit {
        pasteboard.releaseGlobally()
    }

    @Test("COPY-1: nothing is read when the counter did not change")
    func unchanged() async {
        #expect(await clipboard.newCopy() == nil)
        copy("Water the plants")
        #expect(await clipboard.newCopy()?.text == "Water the plants")
        #expect(await clipboard.newCopy() == nil, "the same change is read once")
    }

    @Test("COPY-2: the formatting is saved with the text")
    func formatting() async throws {
        let rtf = Data(#"{\rtf1 \b Lunch\b0  with Ana}"#.utf8)
        copy("Lunch with Ana", [.rtf: rtf, .html: Data("<b>Lunch</b> with Ana".utf8), .tiff: Data([1, 2, 3])])

        let saved = try #require(await clipboard.newCopy())
        #expect(saved.text == "Lunch with Ana")
        #expect(saved.formats[.rtf] == rtf)
        #expect(saved.formats[.html] != nil)
        #expect(saved.formats[.tiff] == nil, "pictures are left out")
    }

    @Test("COPY-2: an address without text becomes text")
    func addressOnly() async {
        pasteboard.clearContents()
        pasteboard.setString("https://bakery.example/menu", forType: .URL)
        #expect(await clipboard.newCopy()?.text == "https://bakery.example/menu")
    }

    @Test("COPY-3: a private copy is skipped, and the next one is saved")
    func privateCopy() async {
        copy("a password", [.init("org.nspasteboard.ConcealedType"): Data()])
        #expect(await clipboard.newCopy() == nil)
        copy("not a password")
        #expect(await clipboard.newCopy()?.text == "not a password")
    }

    @Test("COPY-5: spaces and line breaks alone are not saved", arguments: [" ", "\n", " \t\r\n ", ""])
    func blank(text: String) async {
        copy(text)
        #expect(await clipboard.newCopy() == nil)
    }

    @Test("COPY-2: spaces around a text are kept")
    func spacesAround() async {
        copy("  let answer = 42\n")
        #expect(await clipboard.newCopy()?.text == "  let answer = 42\n")
    }

    @Test("COPY-6: text over the limit is not saved")
    func longText() async {
        copy(String(repeating: "a", count: Copy.sizeLimit + 1))
        #expect(await clipboard.newCopy() == nil)
        copy(String(repeating: "a", count: Copy.sizeLimit))
        #expect(await clipboard.newCopy() != nil)
    }

    @Test("COPY-6: formatting over the limit is dropped, and the text is kept")
    func longFormatting() async throws {
        copy("Short text", [.html: Data(count: Copy.sizeLimit), .rtf: Data(count: 10)])
        let saved = try #require(await clipboard.newCopy())
        #expect(saved.text == "Short text")
        #expect(saved.formats.isEmpty)
    }

    @Test("COPY-11: what Lipici writes is not a new copy")
    func ownWrite() async {
        await clipboard.put(Copy(text: "Picked from the list"))
        #expect(pasteboard.string(forType: .string) == "Picked from the list")
        #expect(await clipboard.newCopy() == nil)
    }

    @Test("LIST-10: a written item has the same text and formatting as the copy")
    func roundTrip() async throws {
        copy("Lunch with Ana", [.html: Data("<b>Lunch</b> with Ana".utf8)])
        let saved = try #require(await clipboard.newCopy())
        copy("Something else")
        _ = await clipboard.newCopy()

        await clipboard.put(saved)
        #expect(pasteboard.string(forType: .string) == "Lunch with Ana")
        #expect(pasteboard.data(forType: .html) == Data("<b>Lunch</b> with Ana".utf8))
    }

    @Test("LIST-10: an item that is still on the clipboard is left alone")
    func stillThere() async throws {
        copy("Lunch with Ana", [.tiff: Data([1, 2, 3])])
        let saved = try #require(await clipboard.newCopy())
        let count = pasteboard.changeCount
        await clipboard.put(saved)
        #expect(pasteboard.changeCount == count)
        #expect(pasteboard.data(forType: .tiff) != nil, "even what Lipici does not save is still there")

        copy("Something new that Lipici has not seen yet")
        await clipboard.put(saved)
        #expect(pasteboard.string(forType: .string) == "Lunch with Ana")
    }

    @Test("COPY-12: what was copied during a pause is not saved afterwards")
    func pause() async {
        copy("copied during a pause")
        await clipboard.skipToNow()
        #expect(await clipboard.newCopy() == nil)
    }

    @Test("COPY-17: what was there before the start is not saved")
    func beforeStart() async {
        copy("from before")
        let started = Clipboard(name: pasteboard.name)
        #expect(await started.newCopy() == nil)
    }

    @Test("COPY-1: the watch reports every copy with its source app, until it is cancelled")
    @MainActor
    func watch() async throws {
        let app = SourceApp(id: "example.chat", name: "Chat", url: nil)
        var saved: [String] = []
        let watch = Task {
            await clipboard.watch(every: .milliseconds(5)) { app } report: { change, source in
                #expect(source == app)
                if case .copy(let copy) = change { saved.append(copy.text) }
            }
        }
        for text in ["one", "two", "three"] {
            copy(text)
            try await waitUntil { saved.last == text }
        }
        watch.cancel()
        await watch.value

        copy("four")
        try await Task.sleep(for: .milliseconds(30))
        #expect(saved == ["one", "two", "three"])
    }

    @Test("SET-5: something that is not saved is still noticed")
    func unsavedChange() async {
        #expect(await clipboard.newChange() == .none)
        copy("a password", [.init("org.nspasteboard.ConcealedType"): Data()])
        #expect(await clipboard.newChange() == .unsaved)
        #expect(await clipboard.newChange() == .none)
        copy("not a password")
        #expect(await clipboard.newChange() == .copy(Copy(text: "not a password")))
        await clipboard.put(Copy(text: "picked"))
        #expect(await clipboard.newChange() == .none)
    }

    @Test("COPY-18: a text that comes a moment after the clipboard was emptied is saved")
    func textInTwoSteps() async {
        let clipboard = Clipboard(name: pasteboard.name) { [name = pasteboard.name] in
            NSPasteboard(name: name).setString("Water the plants", forType: .string)
        }
        pasteboard.clearContents()
        #expect(await clipboard.lookOnce() == .copy(Copy(text: "Water the plants")))
    }

    @Test("COPY-18: a private mark that comes a moment after the text still counts")
    func markInTwoSteps() async {
        let clipboard = Clipboard(name: pasteboard.name) { [name = pasteboard.name] in
            NSPasteboard(name: name).setData(Data(), forType: .init("org.nspasteboard.ConcealedType"))
        }
        copy("a password")
        #expect(await clipboard.lookOnce() == .unsaved)
    }

    @Test("COPY-18: in the running app, the wait takes 50 ms, and only after a change")
    func wait() async {
        let start = ContinuousClock.now
        copy("Water the plants")
        #expect(await clipboard.lookOnce() == .copy(Copy(text: "Water the plants")))
        #expect(ContinuousClock.now - start >= .milliseconds(50))
    }

    @Test("SET-10: an empty clipboard is something else than a copy that is not saved")
    func emptied() async {
        copy("Water the plants")
        _ = await clipboard.newChange()
        pasteboard.clearContents()
        #expect(await clipboard.newChange() == .emptied)
        #expect(await clipboard.newChange() == .none)
    }

    @Test("DEV-3: a text on another device is noticed, but not read")
    func onOtherDevice() async {
        pasteboard.announce()
        #expect(await clipboard.newChange() == .onOtherDevice)
        #expect(await clipboard.newChange() == .none)
    }

    @Test("DEV-6: a text that comes after something else was copied does not count")
    func tooLate() async throws {
        let device = TestOtherDevice()
        let clipboard = Clipboard(name: pasteboard.name, fetch: device.read)
        pasteboard.announce()
        #expect(await clipboard.newChange() == .onOtherDevice)
        async let fetched = clipboard.fetchFromOtherDevice()
        try await waitUntil { device.isAsked }

        copy("Lunch with Ana")
        device.deliver("Water the plants")
        #expect(await fetched == nil)
        #expect(await clipboard.newChange() == .copy(Copy(text: "Lunch with Ana")), "the new copy is not lost")
    }

    @Test("DEV-10: blank and very long texts from another device are not saved either", arguments: [
        " \n", "", String(repeating: "a", count: Copy.sizeLimit + 1),
    ])
    func notWorthKeeping(text: String) async throws {
        let device = TestOtherDevice()
        let clipboard = Clipboard(name: pasteboard.name, fetch: device.read)
        pasteboard.announce()
        _ = await clipboard.newChange()
        async let fetched = clipboard.fetchFromOtherDevice()
        try await waitUntil { device.isAsked }
        device.deliver(text)
        #expect(await fetched == nil)
    }

    @Test("COPY-15: the clipboard is read while the main thread is busy")
    func busyMainThread() async {
        copy("Water the plants")
        let mainThread = await BusyMainThread.start()
        #expect(await clipboard.newCopy()?.text == "Water the plants")
        #expect(mainThread.isBusy, "the clipboard was read in the meantime")
    }

    private nonisolated func copy(_ text: String, _ formats: [NSPasteboard.PasteboardType: Data] = [:]) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        for (type, data) in formats { pasteboard.setData(data, forType: type) }
    }
}

private extension Clipboard {
    /// Looks at the clipboard as the running app does, and returns what was reported.
    @MainActor
    func lookOnce() async -> ClipboardChange {
        var result = ClipboardChange.none
        await look { .unknown } report: { change, _ in result = change }
        return result
    }

    /// The copy that was made since the last call, if there is one to save.
    func newCopy() -> Copy? {
        if case .copy(let copy) = newChange() { copy } else { nil }
    }
}
