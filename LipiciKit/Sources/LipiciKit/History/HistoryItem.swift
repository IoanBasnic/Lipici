import Foundation

/// One row of the history.
struct HistoryItem: Identifiable, Equatable, Sendable {
    let id = UUID()
    let copy: Copy
    /// Found once when the text is copied, so that the list opens quickly even with very long texts.
    let kind: CopyKind
    let app: SourceApp
    let date: Date

    init(copy: Copy, app: SourceApp, date: Date) {
        self.copy = copy
        self.kind = CopyKind(copy.text)
        self.app = app
        self.date = date
    }
}
