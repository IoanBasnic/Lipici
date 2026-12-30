import Foundation
import Testing
@testable import LipiciKit

@Suite("Age")
struct AgeTests {
    private static let calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()
    /// A Wednesday at noon.
    private static let now = calendar.date(from: DateComponents(year: 2026, month: 6, day: 10, hour: 12))!

    @Test("LIST-13: the age is short and easy to read", arguments: [
        (0, "just now"), (59, "just now"), (-30, "just now"),
        (60, "1 min ago"), (125, "2 min ago"), (59 * 60, "59 min ago"),
        (3600, "1 h ago"), (3 * 3600 + 100, "3 h ago"), (23 * 3600, "23 h ago"),
        (24 * 3600, "yesterday"), (35 * 3600, "yesterday"),
        (37 * 3600, "2 days ago"), (4 * 86400, "4 days ago"),
    ] as [(TimeInterval, String)])
    func age(seconds: TimeInterval, text: String) {
        #expect(Language.english.text(age(seconds)) == text)
    }

    @Test("LANG-8: Romanian has a form of its own from 20 on", arguments: [
        (2, "acum 2 zile"), (19, "acum 19 zile"), (20, "acum 20 de zile"), (21, "acum 21 de zile"), (101, "acum 101 zile"),
    ])
    func romanianDays(days: Double, text: String) {
        #expect(Language.romanian.text(age(days * 86400)) == text)
    }

    @Test("LANG-7: the age is short in every language", arguments: [
        (Language.romanian, "acum 5 min"), (.german, "vor 5 Min."), (.french, "il y a 5 min"), (.spanish, "hace 5 min"),
        (.italian, "5 min fa"),
    ])
    func translated(language: Language, text: String) {
        // A space that never breaks stands between the number and its unit.
        #expect(language.text(age(300)).replacing("\u{A0}", with: " ") == text)
    }

    private func age(_ seconds: TimeInterval) -> LocalizedStringResource {
        Age.text(from: Self.now - seconds, to: Self.now, calendar: Self.calendar)
    }
}
