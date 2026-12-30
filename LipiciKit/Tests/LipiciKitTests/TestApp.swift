import AppKit
import Testing
@testable import LipiciKit

/// The whole app with a private clipboard, a keyboard that types nothing, and settings that are not saved.
/// The list opens for real, but fully transparent, so nothing flashes on the screen.
@MainActor
final class TestApp {
    let pasteboard = NSPasteboard.withUniqueName()
    let keyboard = TestKeyboard()
    let otherDevice = TestOtherDevice()
    let defaults = MemoryDefaults()
    let controller: AppController
    /// The app that is in front.
    var front = SourceApp(id: "example.chat", name: "Chat", url: nil)

    /// Lipici looks at the clipboard much more often than in real life, so the tests do not have to wait.
    init(clipboardCheck: Duration = .milliseconds(5), fetchLimit: Duration = .seconds(60)) {
        NSApplication.shared.setActivationPolicy(.accessory)
        var frontmostApp: () -> SourceApp? = { nil }
        controller = AppController(
            keyboard: keyboard,
            clipboard: Clipboard(name: pasteboard.name, settle: {}, fetch: otherDevice.read),
            sources: SourceTracker(frontmostApp: { frontmostApp() }),
            setup: SetupRecord(defaults: defaults),
            preferences: Preferences(defaults: defaults, macLanguage: .english),
            lookAway: LookAwayWatcher(notifications: NotificationCenter(), watchesClicks: false),
            permissionCheck: .milliseconds(10),
            clipboardCheck: clipboardCheck,
            fetchLimit: fetchLimit
        )
        frontmostApp = { [weak self] in self?.front }
        controller.list.panel.alphaValue = 0
    }

    isolated deinit {
        controller.stop()
        pasteboard.releaseGlobally()
    }

    /// Starts as if the setup was finished before.
    func start() async throws {
        SetupRecord(defaults: defaults).finish()
        controller.start()
        try await waitUntil { self.keyboard.isRunning && self.controller.isSaving }
    }

    func copyWithoutWaiting(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    /// Copies a text and waits until it is in the history.
    func copy(_ text: String) async throws {
        copyWithoutWaiting(text)
        try await waitUntil { self.controller.history.items.first?.copy?.text == text }
    }

    /// Copies a text on the other device, and waits until Lipici asks for it.
    func copyOnOtherDevice() async throws {
        pasteboard.announce()
        try await waitUntil { self.otherDevice.isAsked && self.controller.history.items.first?.copy == nil }
    }

    func openList() async throws {
        keyboard.holdPaste()
        try await waitUntil { self.controller.list.isOpen }
    }

    /// The texts in the history, without one that is still on its way.
    var texts: [String] { controller.history.items.compactMap(\.copy?.text) }
    var clipboardText: String? { pasteboard.string(forType: .string) }
}
