import CoreGraphics
import Observation

/// The rows of the open list, and which one is selected.
@MainActor
@Observable
final class ListModel {
    private(set) var rows: [ListRow] = []
    private(set) var selection = 0
    /// The language of the words that Lipici adds to a row (LANG-5).
    var language = Language.english
    /// Counts how often the list was opened, so that it starts at the top every time.
    private(set) var openings = 0

    /// Where the pointer was last. Rows can move under a resting pointer, and that must not select them.
    @ObservationIgnored private var pointer = CGPoint.zero

    var selectedRow: ListRow? {
        rows.indices.contains(selection) ? rows[selection] : nil
    }

    func show(_ rows: [ListRow], pointer: CGPoint) {
        self.rows = rows
        self.pointer = pointer
        selection = 0
        openings += 1
    }

    /// Shows a text that has just arrived. No row moves, because somebody may be about to pick one (DEV-7).
    func fill(_ row: ListRow) {
        guard let index = rows.firstIndex(where: { $0.id == row.id }) else { return }
        rows[index] = row
    }

    func clear() {
        rows = []
        selection = 0
    }

    func moveSelection(by steps: Int) {
        selection = min(max(selection + steps, 0), max(rows.count - 1, 0))
    }

    func pointerMoved(to position: CGPoint, over index: Int) {
        guard position != pointer else { return }
        pointer = position
        selection = index
    }

    /// Finds a row by its number key. Numbers start at 1.
    func row(number: Int) -> ListRow? {
        rows.indices.contains(number - 1) ? rows[number - 1] : nil
    }
}
