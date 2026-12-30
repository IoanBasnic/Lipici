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
    /// The item that arrived last. It is not always the first one, because picked items move up.
    private var newestID: HistoryItem.ID?

    /// The item that was copied last (LIST-17). Its text may still be on its way.
    var latestID: HistoryItem.ID? { items.first { $0.copy == nil }?.id ?? newestID }

    func add(_ copy: Copy, from app: SourceApp, at date: Date = .now) {
        removeReservedRow()
        insert(HistoryItem(copy: copy, app: app, date: date))
    }

    func moveToTop(_ id: HistoryItem.ID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items.insert(items.remove(at: index), at: 0)
    }

    func clear() {
        items = []
        newestID = nil
    }

    // MARK: Texts from other devices

    /// Shows a copy whose text is still on its way (DEV-3). There is never more than one.
    func reserveRow(for app: SourceApp, at date: Date = .now) -> HistoryItem.ID {
        removeReservedRow()
        let item = HistoryItem(copy: nil, app: app, date: date)
        items.insert(item, at: 0)
        return item.id
    }

    /// Fills in the text that has arrived. Without a text, the row leaves again (DEV-6).
    func fillRow(_ id: HistoryItem.ID, with copy: Copy?) {
        guard let item = items.first(where: { $0.id == id && $0.copy == nil }) else { return }
        removeReservedRow()
        if let copy { insert(HistoryItem(id: id, copy: copy, app: item.app, date: item.date)) }
    }

    /// Something else is on the clipboard now, so nobody can get the text any more.
    func removeReservedRow() {
        items.removeAll { $0.copy == nil }
    }

    private func insert(_ item: HistoryItem) {
        // The same text again is not a second item (COPY-9).
        items.removeAll { $0.copy?.text == item.copy?.text }
        items.insert(item, at: 0)
        newestID = item.id
        removeOldest()
    }

    private func removeOldest() {
        if items.count > limit { items.removeLast(items.count - limit) }
    }
}
