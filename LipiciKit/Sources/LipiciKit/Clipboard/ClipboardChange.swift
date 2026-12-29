/// What happened on the clipboard since the last look.
enum ClipboardChange: Equatable, Sendable {
    case none
    /// Something new that Lipici does not save, such as a picture, a file or a private copy.
    case unsaved
    case copy(Copy)
}
