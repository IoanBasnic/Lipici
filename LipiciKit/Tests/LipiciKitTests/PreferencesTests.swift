import Foundation
import Testing
@testable import LipiciKit

@MainActor
@Suite("Preferences")
struct PreferencesTests {
    private let defaults = MemoryDefaults()

    @Test("SET-2, SET-7, DEV-9: until you change something, a hold opens the list, it has 20 copies, and other devices count")
    func firstLaunch() {
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.opening == .hold)
        #expect(preferences.listLength == 20)
        #expect(preferences.savesOtherDevices)
        #expect(preferences.chosenLanguage == nil)
    }

    @Test("SET-7: a number outside of 5 to 50 becomes the nearest possible one", arguments: [
        (5, 5), (9, 9), (50, 50), (4, 5), (0, 5), (-3, 5), (51, 50), (1_000_000, 50),
    ])
    func limits(wanted: Int, result: Int) {
        let preferences = Preferences(defaults: defaults)
        preferences.listLength = wanted
        #expect(preferences.listLength == result)
    }

    @Test("SET-9: a change is still there after a restart")
    func restart() {
        let before = Preferences(defaults: defaults)
        before.opening = .press
        before.listLength = 9
        before.savesOtherDevices = false
        before.chosenLanguage = .romanian

        let after = Preferences(defaults: defaults)
        #expect(after.opening == .press)
        #expect(after.listLength == 9)
        #expect(!after.savesOtherDevices)
        #expect(after.chosenLanguage == .romanian)

        after.chosenLanguage = nil
        #expect(Preferences(defaults: defaults).chosenLanguage == nil)
    }

    @Test("SET-9: values on disk that make no sense do no harm")
    func damaged() {
        defaults.set("sometimes", forKey: "opening")
        defaults.set("many", forKey: "listLength")
        defaults.set("maybe", forKey: "savesOtherDevices")
        defaults.set("tlh", forKey: "language")
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.opening == .hold)
        #expect(preferences.listLength == 20)
        #expect(preferences.savesOtherDevices)
        #expect(preferences.chosenLanguage == nil)

        defaults.set(4000, forKey: "listLength")
        #expect(Preferences(defaults: defaults).listLength == 50)
    }

    @Test("SET-9: every change is reported")
    func reported() {
        let preferences = Preferences(defaults: defaults)
        var changes = 0
        preferences.onChange = { changes += 1 }
        preferences.opening = .press
        preferences.listLength = 12
        preferences.savesOtherDevices = false
        preferences.chosenLanguage = .german
        #expect(changes == 4)
    }
}
