/// What happened on the clipboard since the last look.
enum ClipboardChange: Equatable, Sendable {
    case none
    /// Something new that Lipici does not save, such as a picture, a file or a private copy.
    case unsaved
    /// There is nothing on the clipboard any more (SET-10).
    case emptied
    case copy(Copy)
    /// A text that was copied on another device. Nothing of it was read yet (DEV-3).
    case onOtherDevice
}
