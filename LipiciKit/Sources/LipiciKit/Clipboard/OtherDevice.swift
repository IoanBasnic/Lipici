import AppKit

/// Gets the content of a copy that was made on another device (DEV-4).
///
/// macOS has to fetch it from there first, and that can take seconds. So this has threads of its own.
/// `NSPasteboard` crashes when two threads use it at the same time. The older Pasteboard Manager does not,
/// because every reader has its own `Pasteboard`.
struct OtherDevice: Sendable {
    private static let queue = DispatchQueue(
        label: "Lipici other device", qos: .userInitiated, attributes: .concurrent
    )

    let clipboard: NSPasteboard.Name

    /// Waits for the other device. What it does not deliver is missing in the result.
    @Sendable
    func read(_ types: [NSPasteboard.PasteboardType]) async -> [NSPasteboard.PasteboardType: Data] {
        await withCheckedContinuation { continuation in
            Self.queue.async { continuation.resume(returning: readNow(types)) }
        }
    }

    private func readNow(_ types: [NSPasteboard.PasteboardType]) -> [NSPasteboard.PasteboardType: Data] {
        var created: Pasteboard?
        guard PasteboardCreate(clipboard.rawValue as CFString, &created) == noErr, let pasteboard = created else {
            return [:]
        }
        PasteboardSynchronize(pasteboard)
        var count = 0
        guard PasteboardGetItemCount(pasteboard, &count) == noErr, count > 0 else { return [:] }

        var content: [NSPasteboard.PasteboardType: Data] = [:]
        for type in types {
            let parts = (1...count).compactMap { data(of: type, item: $0, in: pasteboard) }
            // Several texts become several lines, as `NSPasteboard` does it. Formatting cannot be joined.
            if type == .string || parts.count == 1 { content[type] = Data(parts.joined(separator: "\n".utf8)) }
        }
        return content.filter { !$0.value.isEmpty }
    }

    private func data(of type: NSPasteboard.PasteboardType, item number: Int, in pasteboard: Pasteboard) -> Data? {
        var item: PasteboardItemID?
        var data: CFData?
        guard PasteboardGetItemIdentifier(pasteboard, number, &item) == noErr, let item,
              PasteboardCopyItemFlavorData(pasteboard, item, type.rawValue as CFString, &data) == noErr else { return nil }
        return data as Data?
    }
}
