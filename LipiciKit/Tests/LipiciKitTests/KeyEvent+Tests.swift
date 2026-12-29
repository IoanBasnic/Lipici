@testable import LipiciKit

/// Keys that the tests press. The codes are those of a US keyboard.
enum TestKey: Sendable {
    case v, c, x, a, two, three, upArrow, downArrow, returnKey, enter, escape

    var code: UInt16 {
        switch self {
        case .v: KeyCode.v
        case .c: KeyCode.c
        case .x: KeyCode.x
        case .a: 0
        case .two: KeyCode.numberRow[1]
        case .three: KeyCode.numberRow[2]
        case .upArrow: KeyCode.upArrow
        case .downArrow: KeyCode.downArrow
        case .returnKey: KeyCode.returnKey
        case .enter: KeyCode.keypadEnter
        case .escape: KeyCode.escape
        }
    }

    var letter: Character? {
        switch self {
        case .v: "v"
        case .c: "c"
        case .x: "x"
        case .a: "a"
        default: nil
        }
    }
}

extension KeyEvent {
    static func press(_ key: TestKey, _ modifiers: KeyModifiers = []) -> KeyEvent {
        make(.keyDown(isRepeat: false), key, modifiers)
    }

    static func hold(_ key: TestKey, _ modifiers: KeyModifiers = []) -> KeyEvent {
        make(.keyDown(isRepeat: true), key, modifiers)
    }

    static func release(_ key: TestKey, _ modifiers: KeyModifiers = []) -> KeyEvent {
        make(.keyUp, key, modifiers)
    }

    static func modifiers(_ modifiers: KeyModifiers) -> KeyEvent {
        KeyEvent(.modifiersChanged, modifiers: modifiers)
    }

    static let mouseDown = KeyEvent(.mouseDown)

    private static func make(_ kind: Kind, _ key: TestKey, _ modifiers: KeyModifiers) -> KeyEvent {
        KeyEvent(kind, keyCode: key.code, modifiers: modifiers, letter: modifiers.contains(.command) ? key.letter : nil)
    }
}
