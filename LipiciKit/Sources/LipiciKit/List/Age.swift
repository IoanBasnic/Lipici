import Foundation

/// How long ago something was copied, in a few letters (LIST-13).
enum Age {
    static func text(from date: Date, to now: Date, calendar: Calendar = .current) -> LocalizedStringResource {
        let minutes = Int(now.timeIntervalSince(date) / 60)
        if minutes < 1 { return .lipici("just now") }
        if minutes < 60 { return .lipici("\(minutes) min ago") }
        if minutes < 24 * 60 { return .lipici("\(minutes / 60) h ago") }

        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)
        ).day ?? 1
        return days <= 1 ? .lipici("yesterday") : .lipici("\(days) days ago")
    }
}
