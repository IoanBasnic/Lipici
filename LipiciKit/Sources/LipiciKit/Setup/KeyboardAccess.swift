import ApplicationServices

/// Whether macOS lets Lipici see the keyboard and send ⌘V. It can change at any time, so it is never stored.
enum KeyboardAccess {
    static var isAllowed: Bool {
        // The second check asks another process and is slow, so it only runs when the first one says no.
        AXIsProcessTrusted() || CGPreflightPostEventAccess()
    }

    /// Lets macOS show its own question, and puts Lipici on the list in System Settings.
    static func request() {
        CGRequestPostEventAccess()
    }
}
