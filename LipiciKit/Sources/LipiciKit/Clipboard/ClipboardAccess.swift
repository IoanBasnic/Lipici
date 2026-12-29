import AppKit

/// Whether macOS lets Lipici read the clipboard. See "Permission to read the clipboard" in specs/2-capture.md.
enum ClipboardAccess: Equatable, Sendable {
    case allowed
    /// Nobody was asked yet. Some versions of macOS never ask.
    case undecided
    case asksEveryTime
    case denied

    var canRead: Bool {
        self == .allowed || self == .undecided
    }

    /// The state right now. It can change at any time, so it is never stored.
    static var current: ClipboardAccess {
        if #available(macOS 15.4, *) {
            ClipboardAccess(NSPasteboard.general.accessBehavior)
        } else {
            .allowed
        }
    }

    @available(macOS 15.4, *)
    init(_ behavior: NSPasteboard.AccessBehavior) {
        self = switch behavior {
        case .default: .undecided
        case .ask: .asksEveryTime
        case .alwaysAllow: .allowed
        case .alwaysDeny: .denied
        @unknown default: .denied
        }
    }
}
