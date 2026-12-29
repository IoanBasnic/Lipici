import AppKit

/// Connects the keyboard with the list.
@MainActor
public final class AppController {
    private let keys = KeyTap()
    private let panel = ListPanel(rootView: HoldPrototypeView())

    public init() {}

    func start() {
        Task {
            guard await keys.start() else { return }
            for await command in keys.commands { handle(command) }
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
        case .moveSelection, .copyKeyPressed, .keyboardLost:
            break
        }
    }
}
