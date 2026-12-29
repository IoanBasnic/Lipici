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
        #expect(Age.text(from: Self.now - seconds, to: Self.now, calendar: Self.calendar) == text)
    }
}
