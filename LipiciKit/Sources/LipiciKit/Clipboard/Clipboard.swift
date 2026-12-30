import AppKit

/// The only code that writes the clipboard. It also reads it, except for texts on other devices.
///
/// It has its own thread, because macOS can make a read wait: for the app that copied,
/// or while an alert asks for permission (COPY-15).
actor Clipboard {
    typealias Content = [NSPasteboard.PasteboardType: Data]

    private let queue = DispatchSerialQueue(label: "Lipici clipboard", qos: .userInitiated)
    private let pasteboard: NSPasteboard
    /// Waits a moment after a change, until the app has put everything on the clipboard (COPY-18).
    private let settle: @Sendable () async -> Void
    /// Gets what is on another device. The tests play that device.
    private let fetch: @Sendable ([NSPasteboard.PasteboardType]) async -> Content

    /// The change that was handled last. What was there at the start counts as handled (COPY-17).
    private var handledChange: Int
    /// The saved copy that the last handled change put on the clipboard.
    private var handledCopy: Copy?

    /// The rules of macOS are only about the clipboard that all apps share.
    private let isShared: Bool

    nonisolated var unownedExecutor: UnownedSerialExecutor { queue.asUnownedSerialExecutor() }

    init(
        name: NSPasteboard.Name = .general,
        settle: @escaping @Sendable () async -> Void = { try? await Task.sleep(for: .milliseconds(50)) },
        fetch: (@Sendable ([NSPasteboard.PasteboardType]) async -> Content)? = nil
    ) {
        pasteboard = NSPasteboard(name: name)
        self.settle = settle
        self.fetch = fetch ?? OtherDevice(clipboard: name).read
        isShared = name == .general
        handledChange = pasteboard.changeCount
    }

    /// Looks at the clipboard again and again, until the task is cancelled.
    func watch(
        every interval: Duration,
        source: @MainActor @Sendable () -> SourceApp,
        report: @MainActor @Sendable (ClipboardChange, SourceApp) -> Void
    ) async {
        while !Task.isCancelled {
            await look(source: source, report: report)
            // A little tolerance lets macOS wake the Mac less often.
            try? await Task.sleep(for: interval, tolerance: interval / 5)
        }
    }

    /// Looks once, and reports what is new.
    ///
    /// `source` is asked as soon as a change is noticed, before a read that could take a while.
    func look(
        source: @MainActor @Sendable () -> SourceApp,
        report: @MainActor @Sendable (ClipboardChange, SourceApp) -> Void
    ) async {
        guard pasteboard.changeCount != handledChange else { return }
        let app = await source()
        // Many apps empty the clipboard first, and then add the text and its marks one after the other.
        await settle()
        // Somebody else may have looked in the meantime.
        let change = newChange()
        if change != .none { await report(change, app) }
    }

    /// Returns what happened since the last call.
    func newChange() -> ClipboardChange {
        guard pasteboard.changeCount != handledChange else { return .none }
        skipToNow()

        let types = Set(pasteboard.types ?? [])
        if types.isEmpty { return .emptied }
        guard ClipboardRules.maySave(types), access.canRead else { return .unsaved }
        if ClipboardRules.isFromOtherDevice(types) { return .onOtherDevice }

        let text = pasteboard.string(forType: .string) ?? pasteboard.string(forType: .URL)
        guard let copy = Copy(text, readFormat: pasteboard.data(forType:)) else { return .unsaved }
        handledCopy = copy
        return .copy(copy)
    }

    /// Waits for the text that was copied on another device. Everything else goes on in the meantime (DEV-4).
    ///
    /// Returns nil when it does not arrive, or when something else is on the clipboard by then (DEV-6).
    func fetchFromOtherDevice() async -> Copy? {
        let change = handledChange
        let offered = Set(pasteboard.types ?? [])
        let content = await fetch(([.string] + ClipboardRules.savedFormats).filter(offered.contains))

        guard change == handledChange, change == pasteboard.changeCount else { return nil }
        // It is not remembered as handled. So it is written when it is picked, and then stays on this Mac.
        return Copy((content[.string] ?? content[.URL]).map { String(decoding: $0, as: UTF8.self) }) { content[$0] }
    }

    /// Puts an item on the clipboard. It does not count as a new copy (COPY-11).
    /// If it is still there, the clipboard is left alone (LIST-10).
    func put(_ copy: Copy) {
        if copy == handledCopy, pasteboard.changeCount == handledChange { return }
        pasteboard.clearContents()
        pasteboard.setString(copy.text, forType: .string)
        for (type, data) in copy.formats { pasteboard.setData(data, forType: type) }
        skipToNow()
        handledCopy = copy
    }

    /// Ignores everything that was copied until now (COPY-12).
    func skipToNow() {
        handledChange = pasteboard.changeCount
        handledCopy = nil
    }

    /// Drops the last text from memory. The clipboard itself does not change.
    func forget() {
        handledCopy = nil
    }

    /// Whether macOS lets Lipici read right now.
    nonisolated var access: ClipboardAccess {
        isShared ? .current : .allowed
    }

    /// Reads once and throws the result away, so that macOS can ask for permission.
    func readForPermission() {
        guard let type = pasteboard.types?.first else { return }
        _ = pasteboard.data(forType: type)
    }
}
