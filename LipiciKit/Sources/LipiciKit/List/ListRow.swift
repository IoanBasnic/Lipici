import Foundation

/// Everything that one row shows, ready to be drawn.
struct ListRow: Identifiable, Equatable {
    let item: HistoryItem
    let index: Int
    /// The newest copy gets a chip (LIST-17).
    let isLatest: Bool
    let look: AppLook
    let appName: String
    let age: String
    /// What VoiceOver says (LIST-16).
    let spokenText: String

    init(item: HistoryItem, index: Int, isLatest: Bool, look: AppLook, language: Language, now: Date = .now) {
        self.item = item
        self.index = index
        self.isLatest = isLatest
        self.look = look
        appName = item.app.name(in: language)
        age = language.text(Age.text(from: item.date, to: now))
        let text = item.copy == nil ? language.text(CopyKind.onItsWayText) : item.kind.line
        spokenText = [text, appName, age, isLatest ? language.text(.lipici("latest")) : nil]
            .compactMap(\.self).joined(separator: ", ")
    }

    var id: HistoryItem.ID { item.id }
    var kind: CopyKind { item.kind }

    /// The key that pastes this row. Only the first nine rows have one.
    var number: Int? { index < 9 ? index + 1 : nil }

    @MainActor
    static func rows(
        for items: [HistoryItem], latest: HistoryItem.ID?, looks: AppLooks, language: Language, now: Date = .now
    ) -> [ListRow] {
        items.enumerated().map { index, item in
            ListRow(
                item: item, index: index, isLatest: item.id == latest, look: looks.look(for: item.app),
                language: language, now: now
            )
        }
    }
}
