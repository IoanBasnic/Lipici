import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

/// Builds the real menu and reads its items.
@MainActor
@Suite("Menu")
final class MenuTests {
    private let pasteboard = NSPasteboard.withUniqueName()
    private let defaults: UserDefaults
    private let app: AppController

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "LipiciTests.\(UUID().uuidString)"))
        app = AppController(
            keyboard: TestKeyboard(), clipboard: Clipboard(name: pasteboard.name),
            sources: SourceTracker(frontmostApp: { nil }), setup: SetupRecord(defaults: defaults)
        )
    }

    isolated deinit {
        app.stop()
        pasteboard.releaseGlobally()
    }

    @available(macOS 14.4, *)
    @Test("START-6: the menu has Pause, Clear History and Quit, and nothing else")
    func items() {
        #expect(titles() == ["Pause", "Clear History", "Quit Lipici"])
        app.isPaused = true
        #expect(titles() == ["Resume", "Clear History", "Quit Lipici"])
    }

    @available(macOS 14.4, *)
    @Test("START-6: Finish Setup is there while something is missing")
    func finishSetup() {
        app.start()
        #expect(titles() == ["Finish Setup…", "Pause", "Clear History", "Quit Lipici"])
    }

    @Test("START-7: the icon looks different during a pause, and says so")
    func icon() {
        let normal = MenuBarGlyph.image(isPaused: false)
        let paused = MenuBarGlyph.image(isPaused: true)
        #expect(normal.isTemplate && paused.isTemplate, "macOS can draw it in black and in white")
        #expect(normal.tiffRepresentation != paused.tiffRepresentation)
        #expect(paused.accessibilityDescription == "Lipici, paused")
    }

    @available(macOS 14.4, *)
    private func titles() -> [String] {
        let menu = NSHostingMenu(rootView: MenuContent(app: app))
        menu.update()
        return menu.items.filter { !$0.isSeparatorItem }.map(\.title)
    }
}
