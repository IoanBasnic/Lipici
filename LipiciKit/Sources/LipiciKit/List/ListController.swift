import AppKit
import SwiftUI

/// Opens and closes the list.
@MainActor
final class ListController {
    let model = ListModel()
    private(set) lazy var panel = ListPanel(rootView: ListView(model: model) { [weak self] in self?.onPick($0) })

    private let lookAway: LookAwayWatcher
    private let onPick: (ListRow) -> Void
    /// Called when the list was closed because you looked elsewhere.
    private let onDismiss: () -> Void

    init(
        lookAway: LookAwayWatcher = LookAwayWatcher(),
        onPick: @escaping (ListRow) -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self.lookAway = lookAway
        self.onPick = onPick
        self.onDismiss = onDismiss
    }

    var isOpen: Bool { panel.isVisible }

    /// Gets the rows ready. The list can be used from now on, even before it is on the screen.
    func prepare(_ rows: [ListRow], pointer: CGPoint = NSEvent.mouseLocation) {
        model.show(rows, pointer: pointer)
    }

    func open(_ rows: [ListRow], pointer: CGPoint = NSEvent.mouseLocation) {
        prepare(rows, pointer: pointer)
        let screen = NSScreen.screens.first { NSMouseInRect(pointer, $0.frame, false) } ?? NSScreen.main
        panel.show(in: PanelPlacement.frame(
            size: CGSize(width: ListMetrics.width, height: ListMetrics.height(rowCount: rows.count)),
            pointer: pointer,
            screen: screen?.visibleFrame ?? .infinite
        ))
        lookAway.start(window: panel) { [weak self] in
            self?.close()
            self?.onDismiss()
        }
        speakSelection()
    }

    func close() {
        lookAway.stop()
        panel.orderOut(nil)
        // A closed list must not keep texts that are cleared from the history later (COPY-13).
        model.clear()
    }

    /// Shows a text that has just arrived from another device (DEV-7).
    func fill(_ row: ListRow) {
        model.fill(row)
        if isOpen, model.selectedRow?.id == row.id { speakSelection() }
    }

    func moveSelection(by steps: Int) {
        model.moveSelection(by: steps)
        speakSelection()
    }

    /// The list has no focus, so VoiceOver would not notice it by itself (LIST-16).
    private func speakSelection() {
        guard NSWorkspace.shared.isVoiceOverEnabled else { return }
        let text = model.selectedRow?.spokenText ?? model.language.text(.lipici("Nothing copied yet"))
        AccessibilityNotification.Announcement(text).post()
    }
}
