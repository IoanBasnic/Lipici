import Observation

/// What the welcome window knows and does. See specs/4-first-launch.md.
@MainActor
@Observable
final class WelcomeModel {
    enum Permission: Equatable {
        /// macOS has not been asked yet.
        case missing
        /// macOS will not ask again, so the switch in System Settings has to be used.
        case needsSettings
        case allowed
    }

    /// The parts of macOS that the window needs. The tests bring their own.
    struct System {
        /// Tries to watch the keyboard. That is the only sure way to know.
        var startKeyboard: @MainActor () async -> Bool
        var requestKeyboard: @MainActor () -> Void
        var clipboardAccess: @MainActor () -> ClipboardAccess
        /// Reads the clipboard once, so that macOS shows its question.
        var readClipboard: @MainActor () async -> Void
        var open: @MainActor (SystemSetting) -> Void
        var setOpensAtLogin: @MainActor (Bool) -> Void
    }

    private(set) var keyboard = Permission.missing
    private(set) var clipboard = Permission.missing
    var opensAtLogin = true

    private let system: System
    private let onStart: () -> Void
    /// Older versions of macOS never ask. If the state is the same after a read, reading is fine.
    private var hasReadClipboard = false

    init(system: System, onStart: @escaping () -> Void) {
        self.system = system
        self.onStart = onStart
    }

    var canStart: Bool { keyboard == .allowed && clipboard == .allowed }

    func refresh() async {
        keyboard = await system.startKeyboard() ? .allowed : .missing
        refreshClipboard()
    }

    private func refreshClipboard() {
        clipboard = switch system.clipboardAccess() {
        case .allowed: .allowed
        case .undecided: hasReadClipboard ? .allowed : .missing
        case .asksEveryTime, .denied: .needsSettings
        }
    }

    func allowKeyboard() {
        system.requestKeyboard()
        system.open(.keyboard)
    }

    func allowClipboard() async {
        refreshClipboard()
        switch clipboard {
        case .missing:
            await system.readClipboard()
            hasReadClipboard = true
            refreshClipboard()
        case .needsSettings:
            system.open(.clipboard)
        case .allowed:
            break
        }
    }

    func start() {
        system.setOpensAtLogin(opensAtLogin)
        onStart()
    }
}
