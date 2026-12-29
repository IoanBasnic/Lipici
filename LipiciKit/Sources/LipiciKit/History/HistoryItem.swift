import Foundation

/// One row of the history.
struct HistoryItem: Identifiable, Equatable, Sendable {
    let id = UUID()
    let copy: Copy
    let app: SourceApp
    let date: Date
}
