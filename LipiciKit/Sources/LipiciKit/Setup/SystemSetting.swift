import AppKit

/// The places in System Settings that Lipici sends people to.
enum SystemSetting: Equatable, Sendable {
    /// See the keyboard and send ⌘V.
    case keyboard
    /// Read the clipboard without a question every time.
    case clipboard

    /// The name in System Settings. Apple has renamed the first one twice (START-3).
    func name(on version: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion) -> String {
        switch self {
        case .keyboard where version.isAtLeast(27, 3): "System & App Protection Override"
        case .keyboard where version.isAtLeast(27, 0): "Device Control and Data Access"
        case .keyboard: "Accessibility"
        case .clipboard: "Paste from Other Apps"
        }
    }

    /// What to do there. macOS 27.3 has an own list to choose from instead of a switch.
    func instruction(on version: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion) -> String {
        switch self {
        case .keyboard where version.isAtLeast(27, 3):
            "Click +, choose Lipici, and then “Override System Protections”, so that it works in every app."
        case .keyboard, .clipboard:
            "Switch on Lipici in the list."
        }
    }

    var url: URL? {
        let page = switch self {
        case .keyboard: "Privacy_Accessibility"
        case .clipboard: "Privacy_Pasteboard"
        }
        return URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?\(page)")
    }

    @MainActor
    func open() {
        if let url { NSWorkspace.shared.open(url) }
    }
}

private extension OperatingSystemVersion {
    func isAtLeast(_ major: Int, _ minor: Int) -> Bool {
        (majorVersion, minorVersion) >= (major, minor)
    }
}
