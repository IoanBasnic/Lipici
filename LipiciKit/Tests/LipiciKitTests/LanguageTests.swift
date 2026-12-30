import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

@MainActor
@Suite("Language of Lipici", .oneAtATime)
struct LanguageTests {
    private let test = TestApp()
    private var preferences: Preferences { test.controller.preferences }

    @Test("LANG-3: Lipici speaks six languages, and everybody can read the name of theirs")
    func names() {
        #expect(Language.allCases.map(\.name) == ["English", "Română", "Deutsch", "Français", "Español", "Italiano"])
    }

    @Test("LANG-4: Lipici takes the first language of the Mac that it speaks, and English when there is none", arguments: [
        (["ro-RO", "en-RO"], Language.romanian), (["en-RO", "ro-RO"], .english), (["ro-MD"], .romanian),
        (["de-AT"], .german), (["fr-CA"], .french), (["es-419"], .spanish), (["it-CH"], .italian),
        (["pl-PL", "de-DE", "en"], .german), (["ja-JP"], .english), ([], .english),
    ])
    func best(languages: [String], best: Language) {
        #expect(Language.best(for: languages) == best)
    }

    @Test("LANG-5: a language that was chosen counts more than the one of the Mac")
    func chosen() {
        let preferences = Preferences(defaults: MemoryDefaults(), macLanguage: .german)
        #expect(preferences.language == .german)
        preferences.chosenLanguage = .italian
        #expect(preferences.language == .italian)
        preferences.chosenLanguage = nil
        #expect(preferences.language == .german)
    }

    @available(macOS 14.4, *)
    @Test("LANG-5: the menu changes at once")
    func menu() async throws {
        let menu = NSHostingMenu(rootView: MenuContent(app: test.controller))
        menu.update()
        preferences.chosenLanguage = .romanian
        try await waitUntil {
            menu.items.filter { !$0.isSeparatorItem }.map(\.title) == [
                "Suspendați", "Ștergeți istoricul", "Configurări…", "Închideți Lipici",
            ]
        }
        #expect(MenuBarGlyph.image(isPaused: true, language: .romanian).accessibilityDescription == "Lipici, suspendat")
    }

    @Test("LANG-5: the list has the new language, also for VoiceOver")
    func list() async throws {
        try await test.start()
        try await test.copy("Apa plantelor")
        try await test.copyOnOtherDevice()
        preferences.chosenLanguage = .romanian
        try await test.openList()
        #expect(test.controller.list.model.language == .romanian)
        #expect(test.controller.list.model.rows.map(\.appName) == ["Alt dispozitiv", "Chat"])
        #expect(test.controller.list.model.rows.map(\.spokenText) == [
            "Pe drum…, Alt dispozitiv, chiar acum, ultimul text copiat", "Apa plantelor, Chat, chiar acum",
        ])
    }

    @Test("LANG-5: an open window changes at once, with its title and its size", arguments: [Language.romanian, .french])
    func openWindow(language: Language) async throws {
        for makeWindow in [{ NSWindow.settings(for: $0) }, { NSWindow.welcome(for: self.test.controller, preferences: $0) }] {
            let preferences = Preferences(defaults: MemoryDefaults(), macLanguage: .english)
            let window = makeWindow(preferences)
            let english = try await picture(of: window)
            preferences.chosenLanguage = language
            let changed = try await picture(of: window)

            let alreadyChosen = Preferences(defaults: MemoryDefaults(), macLanguage: language)
            alreadyChosen.chosenLanguage = language
            let expected = makeWindow(alreadyChosen)
            #expect(try await picture(of: expected) == changed)
            #expect(changed != english)
            #expect(window.title == expected.title)
            #expect(window.frame.size == expected.frame.size)
        }
    }

    /// Draws a window that is not on the screen.
    private func picture(of window: NSWindow) async throws -> Data {
        window.alphaValue = 0
        window.orderFrontRegardless()
        try await Task.sleep(for: .milliseconds(150))
        let view = try #require(window.contentView)
        let picture = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: picture)
        return try #require(picture.tiffRepresentation)
    }
}
