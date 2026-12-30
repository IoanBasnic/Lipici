import AppKit

/// The places in System Settings that Lipici sends people to.
enum SystemSetting: Equatable, Sendable {
    /// See the keyboard and send ⌘V.
    case keyboard
    /// Read the clipboard without a question every time.
    case clipboard

    /// The name in System Settings, in the language of this Mac (LANG-6).
    ///
    /// If macOS does not tell it, this is the English name. Apple has renamed the first one twice (START-3).
    func name(
        on version: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion,
        words: SystemWords? = .current
    ) -> String {
        switch self {
        case .keyboard:
            if let name = words?["ACCESSIBILITY"] { return name }
            if version.isAtLeast(27, 3) { return "System & App Protection Override" }
            return version.isAtLeast(27, 0) ? "Device Control and Data Access" : "Accessibility"
        case .clipboard:
            return words?["PASTEBOARD_ACCESS"] ?? "Paste from Other Apps"
        }
    }

    /// What to do there. macOS 27.3 has an own list to choose from instead of a switch.
    func instruction(
        on version: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion,
        words: SystemWords? = .current
    ) -> LocalizedStringResource {
        guard self == .keyboard, version.isAtLeast(27, 3) else { return .lipici("Switch on Lipici in the list.") }
        let choice = words?["ACCESSIBILITY_ADD_BYPASS"] ?? "Override System Protections"
        return .lipici("Click +, choose Lipici, and then “\(choice)”, so that it works in every app.")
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
