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
}
