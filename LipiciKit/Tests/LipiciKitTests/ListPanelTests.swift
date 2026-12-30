import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

extension WindowTests {
    /// Opens the real panel, but fully transparent, so nothing flashes on the screen.
    @MainActor
    @Suite("List panel")
    struct ListPanelTests {
        init() {
            NSApplication.shared.setActivationPolicy(.accessory)
        }

        @Test("LIST-2: the list never takes the focus")
        func noFocus() {
            let list = makeList()
            defer { list.close() }
            list.open(.samples(5), pointer: CGPoint(x: 300, y: 500))

            #expect(list.isOpen)
            #expect(!list.panel.canBecomeKey)
            #expect(!list.panel.isKeyWindow)
            #expect(!NSApp.isActive)
            #expect(list.panel.styleMask.contains(.nonactivatingPanel))
            #expect(list.panel.collectionBehavior.contains(.fullScreenAuxiliary))
        }

        @Test("LIST-8: a click pastes the row, although the panel is not the key window")
        func click() async throws {
            var picked: [Int] = []
            let list = makeList { picked.append($0.index) }
            defer { list.close() }
            list.open(.samples(5), pointer: CGPoint(x: 300, y: 500))

            // The middle of row 3, counted from the bottom of the window.
            let fromTop = ListMetrics.padding + 2.5 * ListMetrics.rowHeight + 2 * ListMetrics.rowSpacing
            let point = CGPoint(x: ListMetrics.width / 2, y: list.panel.frame.height - fromTop)
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                // A finger needs a moment too, and SwiftUI uses it to update.
                try await Task.sleep(for: .milliseconds(50))
                let event = try #require(NSEvent.mouseEvent(
                    with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: list.panel.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
                ))
                list.panel.sendEvent(event)
            }
            try await waitUntil { !picked.isEmpty }
            #expect(picked == [2])
        }

        @Test("LIST-9: a switch to another app or another space closes the list", arguments: [
            NSWorkspace.didActivateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification,
        ])
        func appSwitch(notification: Notification.Name) {
            var dismissals = 0
            let workspace = NotificationCenter()
            let list = ListController(
                lookAway: LookAwayWatcher(notifications: workspace, watchesClicks: false),
                onPick: { _ in }, onDismiss: { dismissals += 1 }
            )
            list.panel.alphaValue = 0
            list.open(.samples(3), pointer: CGPoint(x: 300, y: 500))

            workspace.post(name: notification, object: nil)
            #expect(!list.isOpen)
            #expect(dismissals == 1)

            workspace.post(name: notification, object: nil)
            #expect(dismissals == 1, "a closed list does not listen any more")
        }

        @Test("LIST-1: the panel has the right height for its rows", arguments: [0, 1, 3, 9])
        func height(count: Int) {
            let model = ListModel()
            model.show(.samples(count), pointer: .zero)
            let view = NSHostingView(rootView: RowStack(model: model) { _ in })
            #expect(view.fittingSize == CGSize(width: ListMetrics.width, height: ListMetrics.height(rowCount: count)))
        }

        @Test("LIST-15: the list is on screen in less than 100 ms")
        func openingTime() {
            let list = makeList()
            defer { list.close() }
            // The longest list, and every text is as long as Lipici accepts.
            let looks = AppLooks()
            let app = SourceApp(id: "example.notebook", name: "Notebook", url: nil)
            let long = String(repeating: "Water the plants. ", count: Copy.sizeLimit / 18)
            let items = (1...Preferences.lengths.upperBound).map { HistoryItem(copy: Copy(text: "\($0) \(long)"), app: app, date: .now) }
            _ = looks.look(for: app)
            let clock = ContinuousClock()

            func open() {
                list.open(ListRow.rows(for: items, latest: items[0].id, looks: looks, language: .romanian), pointer: CGPoint(x: 300, y: 500))
            }
            let first = clock.measure(open)
            list.close()
            let second = clock.measure(open)
            #expect(first < .milliseconds(100), "the first time took \(first)")
            #expect(second < .milliseconds(100), "the second time took \(second)")
        }

        private func makeList(onPick: @escaping (ListRow) -> Void = { _ in }) -> ListController {
            let list = ListController(lookAway: LookAwayWatcher(notifications: NotificationCenter(), watchesClicks: false), onPick: onPick, onDismiss: {})
            list.panel.alphaValue = 0
            return list
        }
    }
}
