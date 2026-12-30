import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

/// Builds the real menu and reads its items.
@MainActor
@Suite("Menu", .oneAtATime)
struct MenuTests {
    private let test = TestApp()
    private var app: AppController { test.controller }

    @available(macOS 14.4, *)
    @Test("START-6: the menu has Pause, Clear History, Settings and Quit, and nothing else")
    func items() {
        #expect(titles() == ["Pause", "Clear History", "Settings…", "Quit Lipici"])
        app.isPaused = true
        #expect(titles() == ["Resume", "Clear History", "Settings…", "Quit Lipici"])
    }

    @available(macOS 14.4, *)
    @Test("SET-1: the settings open from the menu")
    func settings() throws {
        var openings = 0
        app.openSettings = { openings += 1 }
        let menu = NSHostingMenu(rootView: MenuContent(app: app))
        menu.update()
        menu.performActionForItem(at: try #require(menu.items.firstIndex { $0.title == "Settings…" }))
        #expect(openings == 1)
    }

    @available(macOS 14.4, *)
    @Test("START-6: Finish Setup is there while something is missing")
    func finishSetup() {
        app.start()
        #expect(titles() == ["Finish Setup…", "Pause", "Clear History", "Settings…", "Quit Lipici"])
    }

    @Test("START-7: the icon looks different during a pause, and says so")
    func icon() {
        let normal = MenuBarGlyph.image(isPaused: false, language: .english)
        let paused = MenuBarGlyph.image(isPaused: true, language: .english)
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
