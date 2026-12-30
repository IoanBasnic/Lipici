import AppKit
import Testing
@testable import LipiciKit

/// Pause, Clear History, and permissions that come and go.
@MainActor
@Suite("App state", .oneAtATime)
struct AppStateTests {
    private let test = TestApp()

    @Test("COPY-12: nothing is saved during a pause, and nothing from the pause is saved later")
    func pause() async throws {
        try await test.start()
        try await test.copy("before")

        test.controller.isPaused = true
        test.copyWithoutWaiting("during")
        try await Task.sleep(for: .milliseconds(60))
        #expect(test.texts == ["before"])

        test.controller.isPaused = false
        try await waitUntil { test.controller.isSaving }
        try await Task.sleep(for: .milliseconds(60))
        #expect(test.texts == ["before"])
        try await test.copy("after")
        #expect(test.texts == ["after", "before"])
    }

    @Test("COPY-12: the list still opens during a pause")
    func listDuringPause() async throws {
        try await test.start()
        try await test.copy("before")
        test.controller.isPaused = true
        try await test.openList()
        #expect(test.controller.list.model.rows.count == 1)
    }

    @Test("COPY-13: Clear History empties the list and leaves the clipboard alone")
    func clearHistory() async throws {
        try await test.start()
        try await test.copy("Lunch with Ana")
        test.controller.clearHistory()
        #expect(test.texts.isEmpty)
        #expect(test.clipboardText == "Lunch with Ana")
    }

    @Test("COPY-13: a closed list keeps no text either")
    func closedListIsEmpty() async throws {
        try await test.start()
        try await test.copy("Lunch with Ana")
        try await test.openList()
        test.keyboard.press(.escape)
        try await waitUntil { !test.controller.list.isOpen }
        #expect(test.controller.list.model.rows.isEmpty)
    }

    @Test("START-1: pausing and resuming before the setup does not start anything")
    func pauseBeforeSetup() async throws {
        test.controller.start()
        test.controller.isPaused = true
        test.controller.isPaused = false
        try await Task.sleep(for: .milliseconds(50))
        #expect(!test.controller.isSaving)
        #expect(!test.keyboard.isRunning)
    }

    @Test("START-1: the window is wanted on the first launch, and not on the next one")
    func firstLaunch() async throws {
        test.controller.start()
        #expect(test.controller.isSetupNeeded)
        test.controller.finishSetup()
        try await waitUntil { test.keyboard.isRunning && !test.controller.isSetupNeeded }
        #expect(SetupRecord(defaults: test.defaults).isFinished)
    }

    @Test("START-1: the window is wanted again when the permission is missing at launch")
    func missingAtLaunch() async throws {
        SetupRecord(defaults: test.defaults).finish()
        test.keyboard.isAllowed = false
        test.controller.start()
        try await waitUntil { test.controller.isSetupNeeded }
    }

    @Test("START-9: the window comes back when the permission is taken away")
    func takenAway() async throws {
        try await test.start()
        #expect(!test.controller.isSetupNeeded)
        test.keyboard.losePermission()
        try await waitUntil { test.controller.isSetupNeeded }
        #expect(!test.keyboard.isRunning)
    }

    @Test("START-4: Lipici works as soon as the permission is there, without a restart")
    func givenLater() async throws {
        SetupRecord(defaults: test.defaults).finish()
        test.keyboard.isAllowed = false
        test.controller.start()
        try await waitUntil { test.controller.isSetupNeeded }

        test.keyboard.isAllowed = true
        test.controller.finishSetup()
        try await waitUntil {
            test.keyboard.isRunning && !test.controller.isSetupNeeded && test.controller.isSaving
        }
        try await test.copy("Lunch with Ana")
        try await test.openList()
    }
}
