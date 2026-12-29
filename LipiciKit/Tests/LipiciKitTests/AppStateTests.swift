import AppKit
import Testing
@testable import LipiciKit

/// Pause, Clear History, and permissions that come and go.
@MainActor
@Suite("App state", .serialized)
final class AppStateTests {
    private let pasteboard = NSPasteboard.withUniqueName()
    private let keyboard = TestKeyboard()
    private let defaults: UserDefaults
    private let app: AppController

    init() throws {
        NSApplication.shared.setActivationPolicy(.accessory)
        let suite = "LipiciTests.\(UUID().uuidString)"
        defaults = try #require(UserDefaults(suiteName: suite))
        app = AppController(
            keyboard: keyboard,
            clipboard: Clipboard(name: pasteboard.name),
            sources: SourceTracker(frontmostApp: { SourceApp(id: "example.chat", name: "Chat", url: nil) }),
            setup: SetupRecord(defaults: defaults),
            lookAway: .forTests,
            permissionCheck: .milliseconds(10)
        )
        app.list.panel.alphaValue = 0
    }

    isolated deinit {
        app.stop()
        pasteboard.releaseGlobally()
        defaults.dictionaryRepresentation().keys.forEach(defaults.removeObject)
    }

    @Test("COPY-12: nothing is saved during a pause, and nothing from the pause is saved later")
    func pause() async throws {
        try await startApp()
        try await copy("before")

        app.isPaused = true
        copyWithoutWaiting("during")
        try await Task.sleep(for: .milliseconds(400))
        #expect(app.history.items.map(\.copy.text) == ["before"])

        app.isPaused = false
        try await waitUntil { app.isSaving }
        try await Task.sleep(for: .milliseconds(300))
        #expect(app.history.items.map(\.copy.text) == ["before"])
        try await copy("after")
        #expect(app.history.items.map(\.copy.text) == ["after", "before"])
    }

    @Test("COPY-12: the list still opens during a pause")
    func listDuringPause() async throws {
        try await startApp()
        try await copy("before")
        app.isPaused = true
        keyboard.holdPaste()
        try await waitUntil { app.list.isOpen }
        #expect(app.list.model.rows.count == 1)
    }

    @Test("COPY-13: Clear History empties the list and leaves the clipboard alone")
    func clearHistory() async throws {
        try await startApp()
        try await copy("Lunch with Ana")
        app.clearHistory()
        #expect(app.history.items.isEmpty)
        #expect(pasteboard.string(forType: .string) == "Lunch with Ana")
    }

    @Test("COPY-13: a closed list keeps no text either")
    func closedListIsEmpty() async throws {
        try await startApp()
        try await copy("Lunch with Ana")
        keyboard.holdPaste()
        try await waitUntil { app.list.isOpen }
        keyboard.press(.escape)
        try await waitUntil { !app.list.isOpen }
        #expect(app.list.model.rows.isEmpty)
    }

    @Test("START-1: pausing and resuming before the setup does not start anything")
    func pauseBeforeSetup() async throws {
        app.start()
        app.isPaused = true
        app.isPaused = false
        try await Task.sleep(for: .milliseconds(50))
        #expect(!app.isSaving)
        #expect(!keyboard.isRunning)
    }

    @Test("START-1: the window is wanted on the first launch, and not on the next one")
    func firstLaunch() async throws {
        app.start()
        #expect(app.isSetupNeeded)
        app.finishSetup()
        try await waitUntil { keyboard.isRunning }
        #expect(!app.isSetupNeeded)
        #expect(SetupRecord(defaults: defaults).isFinished)
    }

    @Test("START-1: the window is wanted again when the permission is missing at launch")
    func missingAtLaunch() async throws {
        SetupRecord(defaults: defaults).finish()
        keyboard.isAllowed = false
        app.start()
        try await waitUntil { app.isSetupNeeded }
    }

    @Test("START-9: the window comes back when the permission is taken away")
    func takenAway() async throws {
        try await startApp()
        #expect(!app.isSetupNeeded)
        keyboard.losePermission()
        try await waitUntil { app.isSetupNeeded }
        #expect(!keyboard.isRunning)
    }

    @Test("START-4: Lipici works as soon as the permission is there, without a restart")
    func givenLater() async throws {
        SetupRecord(defaults: defaults).finish()
        keyboard.isAllowed = false
        app.start()
        try await waitUntil { app.isSetupNeeded }

        keyboard.isAllowed = true
        app.finishSetup()
        try await waitUntil { keyboard.isRunning && !app.isSetupNeeded && app.isSaving }
        try await copy("Lunch with Ana")
        keyboard.holdPaste()
        try await waitUntil { app.list.isOpen }
    }

    private func startApp() async throws {
        SetupRecord(defaults: defaults).finish()
        app.start()
        try await waitUntil { keyboard.isRunning && app.isSaving }
    }

    private func copyWithoutWaiting(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    private func copy(_ text: String) async throws {
        copyWithoutWaiting(text)
        try await waitUntil { app.history.items.first?.copy.text == text }
    }
}
