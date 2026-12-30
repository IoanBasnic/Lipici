import Foundation

/// One row of the history.
struct HistoryItem: Identifiable, Equatable, Sendable {
    let id: UUID
    /// Is nil while the text is still on its way from another device (DEV-3).
    let copy: Copy?
    /// Found once when the text is copied, so that the list opens quickly even with very long texts.
    let kind: CopyKind
    let app: SourceApp
    let date: Date

    init(id: UUID = UUID(), copy: Copy?, app: SourceApp, date: Date) {
        self.id = id
        self.copy = copy
        self.kind = copy.map { CopyKind($0.text) } ?? .onItsWay
        self.app = app
        self.date = date
    }
}
