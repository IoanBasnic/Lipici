import Foundation
import Observation

/// The last copies, newest first. They live in memory and nowhere else (COPY-14).
@MainActor
@Observable
final class History {
    static let limit = 20

    private(set) var items: [HistoryItem] = []

    func add(_ copy: Copy, from app: SourceApp, at date: Date = .now) {
        items.removeAll { $0.copy.text == copy.text }
        items.insert(HistoryItem(copy: copy, app: app, date: date), at: 0)
        if items.count > Self.limit { items.removeLast() }
    }

    func moveToTop(_ id: HistoryItem.ID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items.insert(items.remove(at: index), at: 0)
    }

    func clear() {
        items = []
    }
}
