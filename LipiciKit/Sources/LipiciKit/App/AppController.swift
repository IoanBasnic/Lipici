import AppKit

/// Connects the keyboard, the clipboard and the list.
@MainActor
public final class AppController {
    let history = History()

    private let keyboard: any Keyboard
    private let clipboard: Clipboard
    private let sources: SourceTracker
    private let looks = AppLooks()
    private var tasks: [Task<Void, Never>] = []
    private(set) lazy var list = ListController { [weak self] in
        self?.paste($0)
    } onDismiss: { [weak self] in
        self?.keyboard.listDidClose()
    }

    public convenience init() {
        self.init(keyboard: KeyTap(), clipboard: Clipboard(), sources: SourceTracker())
    }

    init(keyboard: any Keyboard, clipboard: Clipboard, sources: SourceTracker) {
        self.keyboard = keyboard
        self.clipboard = clipboard
        self.sources = sources
    }

    func start() {
        stop()
        tasks = [
            Task { await watchKeyboard() },
            Task { await watchClipboard() },
        ]
    }

    /// Stops everything. The Mac then behaves as if Lipici were not there.
    func stop() {
        tasks.forEach { $0.cancel() }
        tasks = []
        list.close()
        keyboard.stop()
    }

    private func watchKeyboard() async {
        guard await keyboard.start() else { return }
        for await command in keyboard.commands { handle(command) }
    }

    private func watchClipboard() async {
        await clipboard.watch { [sources] in
            sources.takeSource()
        } save: { [history, looks] copy, app in
            history.add(copy, from: app)
            // Loading an icon takes a moment, so it happens now and not when the list opens.
            _ = looks.look(for: app)
        }
    }

    private func handle(_ command: KeyCommand) {
        switch command {
        case .openList:
            openList()
        case .closeList:
            list.close()
        case .moveSelection(let steps):
            list.moveSelection(by: steps)
        case .pasteSelection:
            paste(list.model.selectedRow)
        case .pasteRow(let number):
            paste(list.model.row(number: number))
        case .copyKeyPressed:
            sources.copyKeyPressed()
        case .keyboardLost:
            list.close()
        }
    }

    private func openList() {
        let rows = ListRow.rows(for: history.items, looks: looks)
        guard keyboard.listDidOpen(rowCount: rows.count) else { return }
        list.open(rows)
    }

    private func paste(_ row: ListRow?) {
        list.close()
        keyboard.listDidClose()
        guard let row else { return }
        history.moveToTop(row.id)
        Task {
            await clipboard.put(row.item.copy)
            keyboard.sendPaste()
        }
    }
}
