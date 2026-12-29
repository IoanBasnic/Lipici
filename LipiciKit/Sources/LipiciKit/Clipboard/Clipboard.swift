import AppKit

/// The only code that reads and writes the clipboard.
///
/// It has its own thread, because macOS can make a read wait: for the app that copied,
/// or while an alert asks for permission (COPY-15).
actor Clipboard {
    private let queue = DispatchSerialQueue(label: "Lipici clipboard", qos: .userInitiated)
    private let pasteboard: NSPasteboard
    /// The change that was handled last. What was there at the start counts as handled (COPY-17).
    private var handledChange: Int
    /// The saved copy that the last handled change put on the clipboard.
    private var handledCopy: Copy?

    /// The rules of macOS are only about the clipboard that all apps share.
    private let isShared: Bool

    nonisolated var unownedExecutor: UnownedSerialExecutor { queue.asUnownedSerialExecutor() }

    init(name: NSPasteboard.Name = .general) {
        pasteboard = NSPasteboard(name: name)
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
        // Somebody else may have looked in the meantime.
        let change = newChange()
        if change != .none { await report(change, app) }
    }

    /// Returns what happened since the last call.
    func newChange() -> ClipboardChange {
        guard pasteboard.changeCount != handledChange else { return .none }
        skipToNow()

        guard ClipboardRules.maySave(Set(pasteboard.types ?? [])), access.canRead else { return .unsaved }
        guard let text = pasteboard.string(forType: .string) ?? pasteboard.string(forType: .URL),
              text.utf8.count <= Copy.sizeLimit,
              text.contains(where: { !$0.isWhitespace }) else { return .unsaved }
        let copy = Copy(text: text, formats: formats())
        handledCopy = copy
        return .copy(copy)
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

    private func formats() -> [NSPasteboard.PasteboardType: Data] {
        var formats: [NSPasteboard.PasteboardType: Data] = [:]
        for type in ClipboardRules.savedFormats { formats[type] = pasteboard.data(forType: type) }
        let size = formats.values.reduce(0) { $0 + $1.count }
        return size <= Copy.sizeLimit ? formats : [:]
    }
}
