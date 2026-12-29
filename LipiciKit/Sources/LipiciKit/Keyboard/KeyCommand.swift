/// What the keyboard thread asks the rest of the app to do.
enum KeyCommand: Equatable, Sendable {
    case openList
    case closeList
    case moveSelection(by: Int)
    case pasteSelection
    /// Rows count from 1, like the number keys.
    case pasteRow(Int)
    case copyKeyPressed
    /// macOS no longer allows Lipici to see the keyboard.
    case keyboardLost
}
