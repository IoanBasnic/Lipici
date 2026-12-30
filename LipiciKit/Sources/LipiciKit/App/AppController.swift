import AppKit
import Observation

/// Connects the keyboard, the clipboard and the list.
@MainActor
@Observable
public final class AppController {
    let history = History()
    let preferences: Preferences

    /// While Lipici is paused, it saves nothing. The list still opens (COPY-12).
    var isPaused = false {
        didSet {
            if isPaused { stopSaving() } else if oldValue, isWorking { startSaving() }
        }
    }

    /// True while something is missing that Lipici needs to work.
    private(set) var isSetupNeeded = false

    /// Open the two windows of Lipici. The tests leave them empty.
    @ObservationIgnored var openSetup: () -> Void = {}
    @ObservationIgnored var openSettings: () -> Void = {}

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
    private let clipboardCheck: Duration
    /// How long a text from another device may take (DEV-6).
    private let fetchLimit: Duration

    @ObservationIgnored private var commandTask: Task<Void, Never>?
    @ObservationIgnored private var permissionTask: Task<Void, Never>?
    @ObservationIgnored private var savingTask: Task<Void, Never>?
    @ObservationIgnored private var fetchTask: Task<Void, Never>?
    @ObservationIgnored private var activity: (any NSObjectProtocol)?

    public convenience init() {
        self.init(
            keyboard: KeyTap(), clipboard: Clipboard(), sources: SourceTracker(), setup: SetupRecord(),
            preferences: Preferences()
        )
    }

    init(
        keyboard: any Keyboard,
        clipboard: Clipboard,
        sources: SourceTracker,
        setup: SetupRecord,
        preferences: Preferences,
        lookAway: LookAwayWatcher = LookAwayWatcher(),
        permissionCheck: Duration = .seconds(3),
        clipboardCheck: Duration = .milliseconds(250),
        fetchLimit: Duration = .seconds(60)
    ) {
        self.keyboard = keyboard
        self.clipboard = clipboard
        self.sources = sources
        self.setup = setup
        self.preferences = preferences
        self.lookAway = lookAway
        self.permissionCheck = permissionCheck
        self.clipboardCheck = clipboardCheck
        self.fetchLimit = fetchLimit
    }

    // MARK: Start and stop

    func start() {
        // macOS slows down apps without a window. The hold time and new copies cannot wait.
        activity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep, reason: "Notices a held ⌘V and new copies"
        )
        commandTask = Task { [weak self, commands = keyboard.commands] in
            for await command in commands { await self?.handle(command) }
        }
        preferences.onChange = { [weak self] in self?.applyPreferences() }
        applyPreferences()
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
        keyboard.isNewestCopyListed = false
        Task { await clipboard.forget() }
    }

    /// Makes the settings work at once (SET-9).
    private func applyPreferences() {
        history.limit = preferences.listLength
        keyboard.opening = preferences.opening
        list.model.language = preferences.language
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
        fetchTask?.cancel()
        history.removeReservedRow()
        isSaving = false
        // From now on, nobody knows what is on the clipboard.
        keyboard.isNewestCopyListed = false
    }

    private func startSaving() {
        stopSaving()
        savingTask = Task { [weak self, clipboard, sources, clipboardCheck] in
            await clipboard.skipToNow()
            guard !Task.isCancelled else { return }
            self?.isSaving = true
            await clipboard.watch(every: clipboardCheck) {
                sources.takeSource()
            } report: { change, app in
                self?.save(change, from: app)
            }
        }
    }

    private func save(_ change: ClipboardChange, from app: SourceApp) {
        // A look that began before a pause must not save anything during it.
        guard isSaving, change != .none else { return }
        history.removeReservedRow()
        switch change {
        case .copy(let copy):
            history.add(copy, from: app)
            keyboard.isNewestCopyListed = true
            // Loading an icon takes a moment, so it happens now and not when the list opens.
            _ = looks.look(for: app)
        case .onOtherDevice where preferences.savesOtherDevices:
            fetchFromOtherDevice()
            keyboard.isNewestCopyListed = true
        case .emptied:
            // There is nothing that ⌘V could paste directly (SET-10).
            keyboard.isNewestCopyListed = true
        case .none, .unsaved, .onOtherDevice:
            keyboard.isNewestCopyListed = false
        }
    }

    /// Shows a row at once, and fills in the text when it arrives (DEV-3).
    private func fetchFromOtherDevice() {
        let row = history.reserveRow(for: .otherDevice)
        fetchTask = Task { [weak self, clipboard] in
            let copy = await clipboard.fetchFromOtherDevice()
            guard !Task.isCancelled else { return }
            self?.fill(row, with: copy)
        }
        // A device that is gone can keep macOS waiting for a very long time.
        Task { [weak self, fetchLimit] in
            try? await Task.sleep(for: fetchLimit, tolerance: fetchLimit / 10)
            self?.fill(row, with: nil)
        }
    }

    private func fill(_ id: HistoryItem.ID, with copy: Copy?) {
        // The row has its text already, or something else was copied or pasted in the meantime (DEV-6).
        guard history.items.contains(where: { $0.id == id && $0.copy == nil }) else { return }
        history.fillRow(id, with: copy)
        keyboard.isNewestCopyListed = copy != nil
        if let row = rows().first(where: { $0.id == id }) { list.fill(row) }
    }

    // MARK: The list

    private func handle(_ command: KeyCommand) async {
        switch command {
        case .openList:
            openList()
        case .openListAtOnce:
            await openListAtOnce()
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

    /// Nobody held ⌘V, so the last look at the clipboard can be too old to know what is on it.
    private func openListAtOnce() async {
        if isSaving {
            await clipboard.look { [sources] in
                sources.takeSource()
            } report: { [weak self] change, app in
                self?.save(change, from: app)
            }
        }
        if keyboard.isNewestCopyListed {
            openList()
        } else {
            // ⌘V was meant for something that is not in the list (SET-5).
            keyboard.listDidClose()
            keyboard.sendPaste()
        }
    }

    private func openList() {
        let rows = rows()
        if keyboard.listDidOpen(rowCount: rows.count) {
            list.open(rows)
        } else {
            // The next key was faster than the list. It still counts, so ⌘V twice always pastes (SET-4).
            list.prepare(rows)
        }
    }

    private func rows() -> [ListRow] {
        ListRow.rows(for: history.items, latest: history.latestID, looks: looks, language: preferences.language)
    }

    private func paste(_ row: ListRow?) {
        list.close()
        keyboard.listDidClose()
        guard let row else { return }
        history.moveToTop(row.id)
        // Whatever is still on another device cannot be fetched after this (DEV-6).
        if row.item.copy != nil { history.removeReservedRow() }
        Task {
            // A text that is still on its way is on the clipboard already. macOS waits for it (DEV-5).
            if let copy = row.item.copy { await clipboard.put(copy) }
            keyboard.isNewestCopyListed = isSaving
            keyboard.sendPaste()
        }
    }
}
