import Foundation

/// Everything that one row shows, ready to be drawn.
struct ListRow: Identifiable, Equatable {
    let item: HistoryItem
    let index: Int
    let age: String
    let look: AppLook
    /// The newest copy gets a chip (LIST-17).
    let isLatest: Bool

    var id: HistoryItem.ID { item.id }
    var kind: CopyKind { item.kind }
    var appName: String { item.app.name }

    /// The key that pastes this row. Only the first nine rows have one.
    var number: Int? { index < 9 ? index + 1 : nil }

    /// What VoiceOver says.
    var spokenText: String { "\(kind.line), \(appName), \(age)" + (isLatest ? ", latest" : "") }

    @MainActor
    static func rows(
        for items: [HistoryItem], latest: HistoryItem.ID?, looks: AppLooks, now: Date = .now
    ) -> [ListRow] {
        items.enumerated().map { index, item in
            ListRow(
                item: item,
                index: index,
                age: Age.text(from: item.date, to: now),
                look: looks.look(for: item.app),
                isLatest: item.id == latest
            )
        }
    }
}
