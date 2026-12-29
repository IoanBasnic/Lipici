import CoreGraphics

/// The ⌘V that Lipici types to paste an item.
enum PasteKeystroke {
    /// Says that the left ⌘ key is down. Some apps look at the side and not only at ⌘.
    private static let leftCommand = CGEventFlags(rawValue: 0x8)

    /// Returns V going down and up again, both with ⌘ and both marked as sent by Lipici.
    static func events(key: UInt16) -> [CGEvent] {
        let source = CGEventSource(stateID: .combinedSessionState)
        return [true, false].compactMap { isDown in
            let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: isDown)
            event?.flags = [.maskCommand, leftCommand]
            event?.setIntegerValueField(.eventSourceUserData, value: TapLoop.signature)
            return event
        }
    }
}
