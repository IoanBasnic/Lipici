import Foundation

/// Decides what happens to every key press. See specs/1-hold-to-open.md.
///
/// This is plain logic without any macOS types, so it can be tested without a permission.
struct KeyRules: Sendable {
    /// How long ⌘V has to stay down to count as a hold.
    static let holdTime: TimeInterval = 0.25

    enum Phase: Equatable, Sendable {
        case idle
        /// ⌘V is down, and nobody knows yet whether it is a tap or a hold.
        case waiting
        case listOpen
    }

    enum Delivery: Equatable, Sendable {
        /// The current app gets the event.
        case pass
        /// The current app never sees the event.
        case hide
        /// The event is kept back until the answer is clear.
        case keep
        /// The current app gets the kept ⌘V first, and then this event.
        case sendKeptThenPass
    }

    struct Answer: Equatable, Sendable {
        var delivery: Delivery
        var commands: [KeyCommand]

        init(_ delivery: Delivery, _ commands: [KeyCommand] = []) {
            self.delivery = delivery
            self.commands = commands
        }
    }

    /// How ⌘V opens the list. This is a setting (SET-2).
    var opening = ListOpening.hold
    /// False while the clipboard holds something that is not in the list, such as a picture (SET-5).
    var isNewestCopyListed = false

    private(set) var phase = Phase.idle
    /// The key of the last ⌘V. An item is pasted with the same key, so it fits the keyboard layout.
    private(set) var pasteKey = KeyCode.v
    /// How many rows the open list has.
    private var rowCount = 0
    /// Keys whose press the app never saw. It must not see them repeat or go up either.
    private var hiddenKeys: Set<UInt16> = []

    mutating func answer(to event: KeyEvent) -> Answer {
        switch event.kind {
        case .keyDown(let isRepeat):
            keyDown(event, isRepeat: isRepeat)
        case .keyUp:
            keyUp(event)
        case .modifiersChanged:
            event.modifiers == .command ? Answer(.pass) : endWaiting()
        case .mouseDown:
            endWaiting()
        }
    }

    /// Called when ⌘V has been down for `holdTime`.
    mutating func holdTimeIsUp() -> [KeyCommand] {
        guard phase == .waiting else { return [] }
        phase = .listOpen
        rowCount = 0
        hiddenKeys.insert(pasteKey)
        return [.openList]
    }

    /// Returns false when the user has already moved on and the list must not open any more.
    mutating func listDidOpen(rowCount: Int) -> Bool {
        guard phase == .listOpen else { return false }
        self.rowCount = rowCount
        return true
    }

    /// Called when the list was closed by something other than a key.
    mutating func listDidClose() {
        if phase == .listOpen { phase = .idle }
    }

    /// Called when macOS has switched the event tap off. Key releases may have been missed.
    mutating func interrupted() -> Answer {
        defer {
            phase = .idle
            hiddenKeys = []
        }
        return switch phase {
        case .idle: Answer(.pass)
        case .waiting: Answer(.sendKeptThenPass)
        case .listOpen: Answer(.pass, [.closeList])
        }
    }

    private mutating func keyDown(_ event: KeyEvent, isRepeat: Bool) -> Answer {
        if isRepeat, hiddenKeys.contains(event.keyCode) {
            return Answer(.hide, repeatedCommands(for: event))
        }
        // A new press. If the last release was missed, the key is not hidden any more.
        hiddenKeys.remove(event.keyCode)

        var answer = Answer(.pass)
        switch phase {
        case .idle:
            break
        case .waiting where event.keyCode == pasteKey:
            return Answer(.hide)
        case .waiting:
            answer = endWaiting()
        case .listOpen:
            if let commands = listCommands(for: event) {
                hiddenKeys.insert(event.keyCode)
                return Answer(.hide, commands)
            }
            phase = .idle
            answer.commands = [.closeList]
        }

        if isRepeat { return answer }
        if event.isPasteShortcut, answer.delivery == .pass {
            pasteKey = event.keyCode
            if opening == .press, isNewestCopyListed, !event.isFromApp {
                return Answer(.hide, answer.commands + openAtOnce())
            }
            phase = .waiting
            answer.delivery = .keep
        } else if event.isCopyShortcut {
            answer.commands.append(.copyKeyPressed)
        }
        return answer
    }

    private mutating func keyUp(_ event: KeyEvent) -> Answer {
        if hiddenKeys.remove(event.keyCode) != nil { return Answer(.hide) }
        return event.keyCode == pasteKey ? endWaiting() : Answer(.pass)
    }

    /// The kept ⌘V turned out to be a tap.
    private mutating func endWaiting() -> Answer {
        guard phase == .waiting else { return Answer(.pass) }
        phase = .idle
        return Answer(.sendKeptThenPass)
    }

    /// The list comes first, and nobody has to hold anything (SET-3).
    private mutating func openAtOnce() -> [KeyCommand] {
        phase = .listOpen
        rowCount = 0
        hiddenKeys.insert(pasteKey)
        return [.openListAtOnce]
    }

    /// What a key does in the open list, or nil when it is not a key for the list.
    private mutating func listCommands(for event: KeyEvent) -> [KeyCommand]? {
        if opening == .press, event.isPasteShortcut, !event.isFromApp {
            phase = .idle
            return [.pasteSelection]
        }
        guard event.modifiers.isDisjoint(with: [.option, .control]) else { return nil }

        switch event.keyCode {
        case KeyCode.upArrow:
            return [.moveSelection(by: -1)]
        case KeyCode.downArrow:
            return [.moveSelection(by: 1)]
        case KeyCode.returnKey, KeyCode.keypadEnter:
            phase = .idle
            return [.pasteSelection]
        case KeyCode.escape:
            phase = .idle
            return [.closeList]
        default:
            guard let index = KeyCode.numberRow.firstIndex(of: event.keyCode)
                ?? KeyCode.keypad.firstIndex(of: event.keyCode) else { return nil }
            guard index < rowCount else { return [] }
            phase = .idle
            return [.pasteRow(index + 1)]
        }
    }

    /// Only the arrows do something again while they stay down.
    private func repeatedCommands(for event: KeyEvent) -> [KeyCommand] {
        guard phase == .listOpen else { return [] }
        return switch event.keyCode {
        case KeyCode.upArrow: [.moveSelection(by: -1)]
        case KeyCode.downArrow: [.moveSelection(by: 1)]
        default: []
        }
    }
}
