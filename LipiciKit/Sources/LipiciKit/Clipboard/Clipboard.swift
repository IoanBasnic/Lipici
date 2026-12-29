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

    nonisolated var unownedExecutor: UnownedSerialExecutor { queue.asUnownedSerialExecutor() }

    init(name: NSPasteboard.Name = .general) {
        pasteboard = NSPasteboard(name: name)
        handledChange = pasteboard.changeCount
    }

    /// Reports every new copy until the task is cancelled.
    ///
    /// `source` is asked as soon as a change is noticed, before a read that could take a while.
    func watch(
        every interval: Duration = .milliseconds(250),
        source: @MainActor @Sendable () -> SourceApp,
        save: @MainActor @Sendable (Copy, SourceApp) -> Void
    ) async {
        while !Task.isCancelled {
            if pasteboard.changeCount != handledChange {
                let app = await source()
                if let copy = newCopy() { await save(copy, app) }
            }
            // A little tolerance lets macOS wake the Mac less often.
            try? await Task.sleep(for: interval, tolerance: interval / 5)
        }
    }

    /// Returns what was copied since the last call, or nil when there is nothing to save.
    func newCopy() -> Copy? {
        guard pasteboard.changeCount != handledChange else { return nil }
        handledChange = pasteboard.changeCount

        guard ClipboardRules.maySave(Set(pasteboard.types ?? [])), mayRead else { return nil }
        guard let text = pasteboard.string(forType: .string) ?? pasteboard.string(forType: .URL),
              text.utf8.count <= Copy.sizeLimit,
              text.contains(where: { !$0.isWhitespace }) else { return nil }
        return Copy(text: text, formats: formats())
    }

    /// Puts an item on the clipboard. It does not count as a new copy (COPY-11).
    func write(_ copy: Copy) {
        pasteboard.clearContents()
        pasteboard.setString(copy.text, forType: .string)
        for (type, data) in copy.formats { pasteboard.setData(data, forType: type) }
        handledChange = pasteboard.changeCount
    }

    /// Ignores everything that was copied until now (COPY-12).
    func skipToNow() {
        handledChange = pasteboard.changeCount
    }

    private var mayRead: Bool {
        pasteboard.name != .general || ClipboardAccess.current.canRead
    }

    private func formats() -> [NSPasteboard.PasteboardType: Data] {
        var formats: [NSPasteboard.PasteboardType: Data] = [:]
        for type in ClipboardRules.savedFormats { formats[type] = pasteboard.data(forType: type) }
        let size = formats.values.reduce(0) { $0 + $1.count }
        return size <= Copy.sizeLimit ? formats : [:]
    }
}
