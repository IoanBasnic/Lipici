import Foundation

/// Everything that one row shows, ready to be drawn.
struct ListRow: Identifiable, Equatable {
    let item: HistoryItem
    let index: Int
    let kind: CopyKind
    let age: String
    let look: AppLook

    var id: HistoryItem.ID { item.id }
    var appName: String { item.app.name }

    /// The key that pastes this row. Only the first nine rows have one.
    var number: Int? { index < 9 ? index + 1 : nil }

    /// What VoiceOver says.
    var spokenText: String { "\(kind.line), \(appName), \(age)" }

    @MainActor
    static func rows(for items: [HistoryItem], looks: AppLooks, now: Date = .now) -> [ListRow] {
        items.enumerated().map { index, item in
            ListRow(
                item: item,
                index: index,
                kind: CopyKind(item.copy.text),
                age: Age.text(from: item.date, to: now),
                look: looks.look(for: item.app)
            )
        }
    }
}
