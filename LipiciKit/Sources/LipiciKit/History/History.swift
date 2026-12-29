import Foundation
import Observation

/// The last copies, newest first. They live in memory and nowhere else (COPY-14).
@MainActor
@Observable
final class History {
    /// How many items are kept (SET-7). The oldest ones leave at once when it gets smaller (SET-8).
    var limit = Preferences.defaultLength {
        didSet { removeOldest() }
    }

    private(set) var items: [HistoryItem] = []
    /// The item that was copied last. It is not always the first one, because picked items move up (LIST-17).
    private(set) var latestID: HistoryItem.ID?

    func add(_ copy: Copy, from app: SourceApp, at date: Date = .now) {
        let item = HistoryItem(copy: copy, app: app, date: date)
        items.removeAll { $0.copy.text == copy.text }
        items.insert(item, at: 0)
        latestID = item.id
        removeOldest()
    }

    func moveToTop(_ id: HistoryItem.ID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items.insert(items.remove(at: index), at: 0)
    }

    func clear() {
        items = []
        latestID = nil
    }

    private func removeOldest() {
        if items.count > limit { items.removeLast(items.count - limit) }
    }
}
