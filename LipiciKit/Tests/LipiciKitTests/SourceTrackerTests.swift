import AppKit
import Testing
@testable import LipiciKit

@MainActor
@Suite("Source app")
struct SourceTrackerTests {
    private let chat = SourceApp(id: "example.chat", name: "Chat", url: nil)
    private let browser = SourceApp(id: "example.browser", name: "Browser", url: nil)

    @Test("COPY-10: after ⌘C and a quick switch, the copy belongs to the first app")
    func quickSwitch() {
        let screen = Screen(front: chat)
        let tracker = SourceTracker(frontmostApp: { screen.front }, now: { screen.time })
        tracker.copyKeyPressed()
        screen.front = browser
        screen.time += .milliseconds(250)
        #expect(tracker.takeSource() == chat)
    }

    @Test("COPY-10: a copy from a menu belongs to the app in front")
    func menuCopy() {
        let screen = Screen(front: browser)
        let tracker = SourceTracker(frontmostApp: { screen.front }, now: { screen.time })
        #expect(tracker.takeSource() == browser)
    }

    @Test("COPY-10: an old ⌘C that copied nothing does not count")
    func oldPress() {
        let screen = Screen(front: chat)
        let tracker = SourceTracker(frontmostApp: { screen.front }, now: { screen.time })
        tracker.copyKeyPressed()
        screen.front = browser
        screen.time += .seconds(1)
        #expect(tracker.takeSource() == browser)
    }

    @Test("COPY-10: one ⌘C counts for one copy")
    func usedOnce() {
        let screen = Screen(front: chat)
        let tracker = SourceTracker(frontmostApp: { screen.front }, now: { screen.time })
        tracker.copyKeyPressed()
        #expect(tracker.takeSource() == chat)
        screen.front = browser
        #expect(tracker.takeSource() == browser)
    }

    @Test("COPY-10: the name is the one you see in the Finder")
    func finderName() throws {
        let url = URL(filePath: "/System/Applications/TextEdit.app")
        #expect(SourceApp(bundleIdentifier: "com.apple.TextEdit", url: url, name: "x").name == "TextEdit")
        #expect(SourceApp(bundleIdentifier: nil, url: nil, name: "A tool").id == "A tool")
    }

    /// Stands in for the real screen.
    private final class Screen {
        var front: SourceApp?
        var time = ContinuousClock.now
        init(front: SourceApp) { self.front = front }
    }
}
