/// What the keyboard thread asks the rest of the app to do.
enum KeyCommand: Equatable, Sendable {
    case openList
    /// ⌘V went down, and the setting says that the list comes first (SET-3).
    case openListAtOnce
    case closeList
    case moveSelection(by: Int)
    case pasteSelection
    /// Rows count from 1, like the number keys.
    case pasteRow(Int)
    case copyKeyPressed
    /// macOS no longer allows Lipici to see the keyboard.
    case keyboardLost
}
