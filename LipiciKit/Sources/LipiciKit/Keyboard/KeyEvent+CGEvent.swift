import CoreGraphics

extension KeyEvent {
    /// The events that the event tap asks macOS for.
    static let watchedTypes: [CGEventType] = [
        .keyDown, .keyUp, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown,
    ]

    /// Returns nil for events that have no meaning for the key rules.
    init?(_ type: CGEventType, _ event: CGEvent) {
        let kind: Kind
        switch type {
        case .keyDown:
            kind = .keyDown(isRepeat: event.getIntegerValueField(.keyboardEventAutorepeat) != 0)
        case .keyUp:
            kind = .keyUp
        case .flagsChanged:
            kind = .modifiersChanged
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            self.init(.mouseDown)
            return
        default:
            return nil
        }

        let modifiers = KeyModifiers(event.flags)
        self.init(
            kind,
            keyCode: UInt16(truncatingIfNeeded: event.getIntegerValueField(.keyboardEventKeycode)),
            modifiers: modifiers,
            letter: type == .keyDown && modifiers.contains(.command) ? event.letter : nil,
            // Real keys have no process that sent them.
            isFromApp: event.getIntegerValueField(.eventSourceUnixProcessID) != 0
        )
    }
}

extension KeyModifiers {
    init(_ flags: CGEventFlags) {
        self = []
        if flags.contains(.maskCommand) { insert(.command) }
        if flags.contains(.maskShift) { insert(.shift) }
        if flags.contains(.maskAlternate) { insert(.option) }
        if flags.contains(.maskControl) { insert(.control) }
    }
}

private extension CGEvent {
    /// The first letter that this key press types, in lower case.
    var letter: Character? {
        var length = 0
        var characters = [UniChar](repeating: 0, count: 4)
        keyboardGetUnicodeString(maxStringLength: characters.count, actualStringLength: &length, unicodeString: &characters)
        return String(decoding: characters.prefix(length), as: UTF16.self).lowercased().first
    }
}
