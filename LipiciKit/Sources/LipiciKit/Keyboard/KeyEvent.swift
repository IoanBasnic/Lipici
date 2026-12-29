/// A keyboard or mouse event, reduced to what the key rules need.
struct KeyEvent: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case keyDown(isRepeat: Bool)
        case keyUp
        case modifiersChanged
        case mouseDown
    }

    let kind: Kind
    let keyCode: UInt16
    let modifiers: KeyModifiers
    /// The letter that the key types. It is only known while ⌘ is down (KEY-15).
    let letter: Character?
    /// True when another app sent this event, and nobody touched a key.
    let isFromApp: Bool

    init(
        _ kind: Kind, keyCode: UInt16 = 0, modifiers: KeyModifiers = [], letter: Character? = nil, isFromApp: Bool = false
    ) {
        self.kind = kind
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.letter = letter
        self.isFromApp = isFromApp
    }

    /// ⌘V and nothing else (KEY-6).
    var isPasteShortcut: Bool {
        modifiers == .command && types("v", at: KeyCode.v)
    }

    /// ⌘C or ⌘X. Many apps copy more than text with ⇧ or ⌥, so those count too.
    var isCopyShortcut: Bool {
        modifiers.contains(.command) && (types("c", at: KeyCode.c) || types("x", at: KeyCode.x))
    }

    /// Compares the letter, or the position when the layout has no Latin letters (KEY-7).
    private func types(_ wanted: Character, at position: UInt16) -> Bool {
        guard let letter else { return keyCode == position }
        if ("a"..."z").contains(letter) { return letter == wanted }
        // Some layouts have a comma where a US keyboard has V. That key is not ⌘V.
        return letter.isLetter && keyCode == position
    }
}
