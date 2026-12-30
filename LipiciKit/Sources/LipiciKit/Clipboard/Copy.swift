import AppKit

/// One copied text, as it was on the clipboard.
struct Copy: Equatable, Sendable {
    /// Longer texts are not saved, and larger formatting is dropped (COPY-6). In bytes.
    static let sizeLimit = 500_000

    let text: String
    /// Richer versions of the same text, for example RTF and HTML.
    let formats: [NSPasteboard.PasteboardType: Data]

    init(text: String, formats: [NSPasteboard.PasteboardType: Data] = [:]) {
        self.text = text
        self.formats = formats
    }

    /// Is nil for a text that is not worth keeping: none, a blank one, or a very long one (COPY-5, COPY-6).
    init?(_ text: String?, readFormat: (NSPasteboard.PasteboardType) -> Data?) {
        guard let text, text.utf8.count <= Self.sizeLimit, text.contains(where: { !$0.isWhitespace }) else { return nil }
        var formats: [NSPasteboard.PasteboardType: Data] = [:]
        for type in ClipboardRules.savedFormats { formats[type] = readFormat(type) }
        let size = formats.values.reduce(0) { $0 + $1.count }
        self.init(text: text, formats: size <= Self.sizeLimit ? formats : [:])
    }
}
