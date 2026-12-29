/// What the app needs from the keyboard. The tests have their own one, so they never type anything.
@MainActor
protocol Keyboard: AnyObject {
    /// What the keyboard asks for, in the order in which it happened.
    var commands: AsyncStream<KeyCommand> { get }
    var isRunning: Bool { get }

    /// How ⌘V opens the list (SET-2).
    var opening: ListOpening { get set }
    /// Whether the newest thing on the clipboard is also row 1 of the list (SET-5).
    var isNewestCopyListed: Bool { get set }

    /// Makes sure that the keyboard is watched. Can be called as often as you like.
    /// Returns false when macOS does not allow it, or does not allow it any more.
    func ensureRunning() async -> Bool
    /// Stops watching. The keyboard then works as if Lipici were not there.
    func stop()

    /// Says that the list is about to show.
    /// Returns false when the user has already moved on and the list must not show.
    func listDidOpen(rowCount: Int) -> Bool
    /// Says that the list was closed by something other than a key.
    func listDidClose()

    /// Sends ⌘V to the current app.
    func sendPaste()
}
