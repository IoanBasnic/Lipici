import AppKit

/// Connects the keyboard, the clipboard and the list.
@MainActor
public final class AppController {
    let history = History()

    private let keys = KeyTap()
    private let clipboard = Clipboard()
    private let sources = SourceTracker()
    private let panel = ListPanel(rootView: HoldPrototypeView())

    public init() {}

    func start() {
        Task {
            guard await keys.start() else { return }
            for await command in keys.commands { handle(command) }
        }
        Task {
            await clipboard.watch {
                self.sources.takeSource()
            } save: { copy, app in
                self.history.add(copy, from: app)
            }
        }
    }

    private func handle(_ command: KeyCommand) {
        switch command {
        case .openList:
            guard keys.listDidOpen(rowCount: 0) else { return }
            panel.show(at: NSEvent.mouseLocation)
        case .closeList:
            panel.orderOut(nil)
        case .pasteSelection, .pasteRow:
            panel.orderOut(nil)
            keys.sendPaste()
        case .copyKeyPressed:
            sources.copyKeyPressed()
        case .moveSelection, .keyboardLost:
            break
        }
    }
}
