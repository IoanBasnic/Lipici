import AppKit
import Observation

/// Connects the keyboard, the clipboard and the list.
@MainActor
@Observable
public final class AppController {
    let history = History()

    /// While Lipici is paused, it saves nothing. The list still opens (COPY-12).
    var isPaused = false {
        didSet {
            if isPaused { stopSaving() } else if oldValue, isWorking { startSaving() }
        }
    }

    /// True while something is missing that Lipici needs to work.
    private(set) var isSetupNeeded = false

    /// Opens the welcome window. The tests leave this empty.
    @ObservationIgnored var openSetup: () -> Void = {}

    @ObservationIgnored private(set) lazy var list = ListController(lookAway: lookAway) { [weak self] in
        self?.paste($0)
    } onDismiss: { [weak self] in
        self?.keyboard.listDidClose()
    }

    /// True after the setup, also while Lipici is paused.
    private var isWorking: Bool { permissionTask != nil }

    /// True as soon as new copies are saved.
    @ObservationIgnored private(set) var isSaving = false

    let keyboard: any Keyboard
    let clipboard: Clipboard

    private let sources: SourceTracker
    private let setup: SetupRecord
    private let lookAway: LookAwayWatcher
    private let looks = AppLooks()
    private let permissionCheck: Duration

    @ObservationIgnored private var commandTask: Task<Void, Never>?
    @ObservationIgnored private var permissionTask: Task<Void, Never>?
    @ObservationIgnored private var savingTask: Task<Void, Never>?
    @ObservationIgnored private var activity: (any NSObjectProtocol)?

    public convenience init() {
        self.init(keyboard: KeyTap(), clipboard: Clipboard(), sources: SourceTracker(), setup: SetupRecord())
    }

    init(
        keyboard: any Keyboard,
        clipboard: Clipboard,
        sources: SourceTracker,
        setup: SetupRecord,
        lookAway: LookAwayWatcher = LookAwayWatcher(),
        permissionCheck: Duration = .seconds(3)
    ) {
        self.keyboard = keyboard
        self.clipboard = clipboard
        self.sources = sources
        self.setup = setup
        self.lookAway = lookAway
        self.permissionCheck = permissionCheck
    }

    // MARK: Start and stop

    func start() {
        // macOS slows down apps without a window. The hold time and new copies cannot wait.
        activity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep, reason: "Notices a held ⌘V and new copies"
        )
        commandTask = Task { [weak self, commands = keyboard.commands] in
            for await command in commands { self?.handle(command) }
        }
        if setup.isFinished { startWork() } else { askForSetup() }
    }

    /// Called by the welcome window when everything is allowed.
    func finishSetup() {
        setup.finish()
        startWork()
    }

    /// Stops everything. The Mac then behaves as if Lipici were not there.
    func stop() {
        commandTask?.cancel()
        permissionTask?.cancel()
        permissionTask = nil
        stopSaving()
        list.close()
        keyboard.stop()
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
    }

    func clearHistory() {
        history.clear()
        Task { await clipboard.forget() }
    }

    private func startWork() {
        permissionTask?.cancel()
        permissionTask = Task { await watchPermissions() }
        if !isPaused { startSaving() }
    }

    // MARK: Permissions

    /// Starts the keyboard as soon as it is allowed, and notices when a permission goes away (START-9).
    private func watchPermissions() async {
        while !Task.isCancelled {
            let isKeyboardReady = await keyboard.ensureRunning()
            if isKeyboardReady, clipboard.access.canRead {
                isSetupNeeded = false
            } else if !isSetupNeeded {
                askForSetup()
            }
            try? await Task.sleep(for: permissionCheck, tolerance: permissionCheck / 4)
        }
    }

    private func askForSetup() {
        isSetupNeeded = true
        list.close()
        openSetup()
    }

    // MARK: Copies

    private func stopSaving() {
        savingTask?.cancel()
        isSaving = false
    }

    private func startSaving() {
        stopSaving()
        savingTask = Task { [weak self, clipboard, sources, history, looks] in
            await clipboard.skipToNow()
            guard !Task.isCancelled else { return }
            self?.isSaving = true
            await clipboard.watch {
                sources.takeSource()
            } save: { copy, app in
                history.add(copy, from: app)
                // Loading an icon takes a moment, so it happens now and not when the list opens.
                _ = looks.look(for: app)
            }
        }
    }

    // MARK: The list

    private func handle(_ command: KeyCommand) {
        switch command {
        case .openList:
            openList()
        case .closeList, .keyboardLost:
            list.close()
        case .moveSelection(let steps):
            list.moveSelection(by: steps)
        case .pasteSelection:
            paste(list.model.selectedRow)
        case .pasteRow(let number):
            paste(list.model.row(number: number))
        case .copyKeyPressed:
            sources.copyKeyPressed()
        }
    }

    private func openList() {
        let rows = ListRow.rows(for: history.items, latest: history.latestID, looks: looks)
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
