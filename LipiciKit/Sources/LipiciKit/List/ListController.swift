import AppKit
import SwiftUI

/// Opens and closes the list, and notices when you look elsewhere.
@MainActor
final class ListController {
    let model = ListModel()
    private(set) lazy var panel = ListPanel(rootView: ListView(model: model) { [weak self] in self?.onPick($0) })

    private let onPick: (ListRow) -> Void
    /// Called when a click outside or a switch to another app has closed the list.
    private let onDismiss: () -> Void

    private var clickMonitors: [Any] = []
    private var switchObservers: [any NSObjectProtocol] = []

    init(onPick: @escaping (ListRow) -> Void, onDismiss: @escaping () -> Void) {
        self.onPick = onPick
        self.onDismiss = onDismiss
    }

    var isOpen: Bool { panel.isVisible }

    func open(_ rows: [ListRow], pointer: CGPoint = NSEvent.mouseLocation) {
        model.show(rows, pointer: pointer)
        let screen = NSScreen.screens.first { NSMouseInRect(pointer, $0.frame, false) } ?? NSScreen.main
        panel.show(in: PanelPlacement.frame(
            size: CGSize(width: ListMetrics.width, height: ListMetrics.height(rowCount: rows.count)),
            pointer: pointer,
            screen: screen?.visibleFrame ?? .infinite
        ))
        watchForDismissal()
        speakSelection()
    }

    func close() {
        clickMonitors.forEach(NSEvent.removeMonitor)
        clickMonitors = []
        switchObservers.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
        switchObservers = []
        panel.orderOut(nil)
    }

    func moveSelection(by steps: Int) {
        model.moveSelection(by: steps)
        speakSelection()
    }

    // MARK: Closing without a pick (LIST-9)

    private func dismiss() {
        guard isOpen else { return }
        close()
        onDismiss()
    }

    private func watchForDismissal() {
        guard clickMonitors.isEmpty else { return }
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]

        // Clicks in other apps. macOS calls both monitors on the main thread.
        let outside = NSEvent.addGlobalMonitorForEvents(matching: clicks) { [weak self] _ in
            MainActor.assumeIsolated { self?.dismiss() }
        }
        // Clicks in Lipici itself, for example on its icon in the menu bar.
        let inside = NSEvent.addLocalMonitorForEvents(matching: clicks) { [weak self] event in
            MainActor.assumeIsolated {
                if let self, event.window !== self.panel { self.dismiss() }
            }
            return event
        }
        clickMonitors = [outside, inside].compactMap(\.self)

        switchObservers = [
            NSWorkspace.didActivateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification,
        ].map { name in
            NSWorkspace.shared.notificationCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.dismiss() }
            }
        }
    }

    // MARK: VoiceOver (LIST-16)

    /// The list has no focus, so VoiceOver would not notice it by itself.
    private func speakSelection() {
        guard NSWorkspace.shared.isVoiceOverEnabled else { return }
        AccessibilityNotification.Announcement(model.selectedRow?.spokenText ?? "Nothing copied yet").post()
    }
}
