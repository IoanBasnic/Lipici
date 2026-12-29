import Carbon.HIToolbox

/// The positions of keys on the keyboard, as macOS numbers them.
enum KeyCode {
    static let v = UInt16(kVK_ANSI_V)
    static let c = UInt16(kVK_ANSI_C)
    static let x = UInt16(kVK_ANSI_X)

    static let upArrow = UInt16(kVK_UpArrow)
    static let downArrow = UInt16(kVK_DownArrow)
    static let returnKey = UInt16(kVK_Return)
    static let keypadEnter = UInt16(kVK_ANSI_KeypadEnter)
    static let escape = UInt16(kVK_Escape)

    /// The keys 1 to 9 above the letters.
    static let numberRow = [
        kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5, kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9,
    ].map(UInt16.init)

    /// The keys 1 to 9 on the number pad.
    static let keypad = [
        kVK_ANSI_Keypad1, kVK_ANSI_Keypad2, kVK_ANSI_Keypad3, kVK_ANSI_Keypad4, kVK_ANSI_Keypad5,
        kVK_ANSI_Keypad6, kVK_ANSI_Keypad7, kVK_ANSI_Keypad8, kVK_ANSI_Keypad9,
    ].map(UInt16.init)
}
