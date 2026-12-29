import Testing
@testable import LipiciKit

@Suite("Key rules")
struct KeyRulesTests {
    private var rules = KeyRules()

    // MARK: Tap

    @Test("KEY-1: ⌘V is kept back when it goes down")
    mutating func keepsPasteBack() {
        #expect(rules.answer(to: .press(.v, .command)) == .init(.keep))
        #expect(rules.phase == .waiting)
    }

    @Test("KEY-2: releasing V sends the kept ⌘V before the release")
    mutating func releasingV() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.sendKeptThenPass))
        #expect(rules.phase == .idle)
    }

    @Test("KEY-2: releasing ⌘ first sends the kept ⌘V too, and V may go up afterwards")
    mutating func releasingCommandFirst() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .modifiers([])) == .init(.sendKeptThenPass))
        #expect(rules.answer(to: .release(.v)) == .init(.pass))
    }

    @Test("KEY-2: many taps in a row are all sent")
    mutating func manyTaps() {
        for _ in 1...50 {
            #expect(rules.answer(to: .press(.v, .command)).delivery == .keep)
            #expect(rules.answer(to: .release(.v, .command)).delivery == .sendKeptThenPass)
        }
    }

    // MARK: Hold

    @Test("KEY-3: the list opens when the hold time is up")
    mutating func holdOpensList() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.holdTimeIsUp() == [.openList])
        #expect(rules.phase == .listOpen)
    }

    @Test("KEY-3: nothing opens when the key was released before")
    mutating func lateTimer() {
        _ = rules.answer(to: .press(.v, .command))
        _ = rules.answer(to: .release(.v, .command))
        #expect(rules.holdTimeIsUp().isEmpty)
        #expect(rules.phase == .idle)
    }

    @Test("KEY-4: repeats of a held ⌘V never reach the app, before and after the list opens")
    mutating func repeatsAreHidden() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .hold(.v, .command)) == .init(.hide))
        _ = rules.holdTimeIsUp()
        #expect(rules.answer(to: .hold(.v, .command)) == .init(.hide))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.hide))
    }

    @Test("KEY-4: repeats stay hidden when the list closes while V is still down")
    mutating func repeatsAfterMousePick() {
        openList()
        rules.listDidClose()
        #expect(rules.answer(to: .hold(.v, .command)) == .init(.hide))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.hide))
        #expect(rules.answer(to: .press(.v, .command)) == .init(.keep), "the next press counts again")
    }

    // MARK: Order

    @Test("KEY-5: another key sends the kept ⌘V first")
    mutating func otherKeyWhileWaiting() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .press(.a)) == .init(.sendKeptThenPass))
        #expect(rules.phase == .idle)
        #expect(rules.answer(to: .release(.v)) == .init(.pass))
    }

    @Test("KEY-5: a click sends the kept ⌘V first")
    mutating func clickWhileWaiting() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .mouseDown) == .init(.sendKeptThenPass))
    }

    @Test("KEY-5: a key that goes up while waiting does not count as a new key")
    mutating func earlierKeyGoesUp() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .release(.a, .command)) == .init(.pass))
        #expect(rules.phase == .waiting)
    }

    // MARK: Not touched

    @Test("KEY-6: ⌘V with another modifier passes", arguments: [
        KeyModifiers.shift, .option, .control, [.shift, .option],
    ])
    mutating func otherShortcuts(extra: KeyModifiers) {
        #expect(rules.answer(to: .press(.v, [.command, extra])) == .init(.pass))
        #expect(rules.phase == .idle)
    }

    @Test("Normal typing passes")
    mutating func typing() {
        for event in [KeyEvent.press(.v), .hold(.v), .release(.v), .press(.a, .shift), .press(.returnKey), .mouseDown] {
            #expect(rules.answer(to: event) == .init(.pass))
        }
    }

    // MARK: Layouts

    @Test("KEY-7: the letter counts, not the position")
    mutating func otherLayouts() {
        // On a Dvorak keyboard, V is where a US keyboard has the full stop.
        let dvorakV = KeyEvent(.keyDown(isRepeat: false), keyCode: 47, modifiers: .command, letter: "v")
        #expect(rules.answer(to: dvorakV) == .init(.keep))
        #expect(rules.pasteKey == 47)

        var other = KeyRules()
        let dvorakK = KeyEvent(.keyDown(isRepeat: false), keyCode: KeyCode.v, modifiers: .command, letter: "k")
        #expect(other.answer(to: dvorakK) == .init(.pass))
    }

    @Test("KEY-7: without a Latin letter, the position counts", arguments: ["м", "ω", nil] as [Character?])
    mutating func nonLatinLayouts(letter: Character?) {
        let event = KeyEvent(.keyDown(isRepeat: false), keyCode: KeyCode.v, modifiers: .command, letter: letter)
        #expect(rules.answer(to: event) == .init(.keep))
    }

    @Test("KEY-7: a comma in the place of V is not ⌘V")
    mutating func punctuation() {
        let event = KeyEvent(.keyDown(isRepeat: false), keyCode: KeyCode.v, modifiers: .command, letter: ",")
        #expect(rules.answer(to: event) == .init(.pass))
    }

    // MARK: Keys for the list

    @Test("KEY-8: the arrows move the selection, also when they repeat")
    mutating func arrows() {
        openList()
        #expect(rules.answer(to: .press(.downArrow)) == .init(.hide, [.moveSelection(by: 1)]))
        #expect(rules.answer(to: .hold(.downArrow)) == .init(.hide, [.moveSelection(by: 1)]))
        #expect(rules.answer(to: .release(.downArrow)) == .init(.hide))
        #expect(rules.answer(to: .press(.upArrow)) == .init(.hide, [.moveSelection(by: -1)]))
    }

    @Test("KEY-8: Return and Enter paste the selection", arguments: [TestKey.returnKey, .enter])
    mutating func confirm(key: TestKey) {
        openList()
        #expect(rules.answer(to: .press(key)) == .init(.hide, [.pasteSelection]))
        #expect(rules.phase == .idle)
        #expect(rules.answer(to: .hold(key)) == .init(.hide), "a held key pastes once")
        #expect(rules.answer(to: .release(key)) == .init(.hide), "the app never sees the release")
    }

    @Test("KEY-8: every number key picks its row", arguments: 1...9)
    mutating func numbers(number: Int) {
        for code in [KeyCode.numberRow[number - 1], KeyCode.keypad[number - 1]] {
            openList()
            let event = KeyEvent(.keyDown(isRepeat: false), keyCode: code, modifiers: [])
            #expect(rules.answer(to: event) == .init(.hide, [.pasteRow(number)]))
            #expect(rules.phase == .idle)
        }
    }

    @Test("KEY-8: the list keys work while ⌘ is still down")
    mutating func commandStillDown() {
        openList()
        #expect(rules.answer(to: .press(.downArrow, .command)) == .init(.hide, [.moveSelection(by: 1)]))
        #expect(rules.answer(to: .press(.two, .command)) == .init(.hide, [.pasteRow(2)]))
    }

    @Test("KEY-8: Esc closes the list")
    mutating func escape() {
        openList()
        #expect(rules.answer(to: .press(.escape)) == .init(.hide, [.closeList]))
        #expect(rules.answer(to: .release(.escape)) == .init(.hide))
        #expect(rules.phase == .idle)
    }

    @Test("LIST-7: a number without a row does nothing and is not typed")
    mutating func numberWithoutRow() {
        openList(rows: 2)
        #expect(rules.answer(to: .press(.three)) == .init(.hide))
        #expect(rules.phase == .listOpen)
    }

    @Test("KEY-9: any other key closes the list and goes to the app")
    mutating func otherKeyClosesList() {
        openList()
        #expect(rules.answer(to: .press(.a)) == .init(.pass, [.closeList]))
        #expect(rules.phase == .idle)
    }

    @Test("KEY-9: with ⌥ or ⌃, a list key is an ordinary shortcut", arguments: [KeyModifiers.option, .control])
    mutating func shortcutClosesList(modifier: KeyModifiers) {
        openList()
        #expect(rules.answer(to: .press(.downArrow, modifier)) == .init(.pass, [.closeList]))
    }

    @Test("KEY-9: ⌘V while the list is open closes it and starts again")
    mutating func pasteWhileOpen() {
        openList()
        _ = rules.answer(to: .release(.v, .command))
        #expect(rules.answer(to: .press(.v, .command)) == .init(.keep, [.closeList]))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.sendKeptThenPass))
    }

    @Test("KEY-10: modifier keys always reach the app")
    mutating func modifiersPass() {
        #expect(rules.answer(to: .modifiers(.command)) == .init(.pass))
        openList()
        #expect(rules.answer(to: .modifiers([])) == .init(.pass))
        #expect(rules.phase == .listOpen, "letting go of ⌘ keeps the list open")
    }

    // MARK: The list first

    @Test("SET-2: the list opens with a hold until somebody changes it")
    func holdIsTheDefault() {
        #expect(rules.opening == .hold)
    }

    @Test("SET-3: with a press, the list opens as soon as ⌘V goes down")
    mutating func press() {
        openWithPress()
        #expect(rules.answer(to: .press(.v, .command)) == .init(.hide, [.openListAtOnce]))
        #expect(rules.phase == .listOpen)
        #expect(rules.answer(to: .hold(.v, .command)) == .init(.hide), "V can stay down as long as it likes")
        #expect(rules.holdTimeIsUp().isEmpty)
        #expect(rules.answer(to: .release(.v, .command)) == .init(.hide))
        #expect(rules.phase == .listOpen)
    }

    @Test("SET-4: with a press, another ⌘V pastes the selected item, once")
    mutating func pressTwice() {
        openWithPress()
        _ = rules.answer(to: .press(.v, .command))
        _ = rules.answer(to: .release(.v, .command))
        #expect(rules.answer(to: .press(.v, .command)) == .init(.hide, [.pasteSelection]))
        #expect(rules.phase == .idle)
        #expect(rules.answer(to: .hold(.v, .command)) == .init(.hide))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.hide))
    }

    @Test("SET-4: with a press, the other keys of the list work as before")
    mutating func pressThenPick() {
        openWithPress()
        _ = rules.answer(to: .press(.v, .command))
        let opened = rules.listDidOpen(rowCount: 3)
        #expect(opened)
        #expect(rules.answer(to: .press(.downArrow, .command)) == .init(.hide, [.moveSelection(by: 1)]))
        #expect(rules.answer(to: .press(.three, .command)) == .init(.hide, [.pasteRow(3)]))
    }

    @Test("SET-5: what is not in the list is pasted with a tap, and a hold opens the list")
    mutating func pressWithoutListedCopy() {
        rules.opening = .press
        #expect(rules.answer(to: .press(.v, .command)) == .init(.keep))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.sendKeptThenPass))

        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.holdTimeIsUp() == [.openList])
    }

    @Test("SET-6: a ⌘V from another app is not a press")
    mutating func pasteFromAnotherApp() {
        openWithPress()
        let sent = KeyEvent(
            .keyDown(isRepeat: false), keyCode: KeyCode.v, modifiers: .command, letter: "v", isFromApp: true
        )
        #expect(rules.answer(to: sent) == .init(.keep))
        #expect(rules.answer(to: .release(.v, .command)) == .init(.sendKeptThenPass))

        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: sent) == .init(.keep, [.closeList]), "it is not the second press either")
    }

    // MARK: Interruptions

    @Test("KEY-12: an interruption sends the kept ⌘V")
    mutating func interruptedWhileWaiting() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.interrupted() == .init(.sendKeptThenPass))
        #expect(rules.phase == .idle)
    }

    @Test("KEY-12: an interruption closes the list")
    mutating func interruptedWhileOpen() {
        openList()
        #expect(rules.interrupted() == .init(.pass, [.closeList]))
        #expect(rules.answer(to: .press(.a)) == .init(.pass))
    }

    @Test("KEY-12: a release that was missed does not block the key")
    mutating func missedRelease() {
        openList()
        _ = rules.answer(to: .press(.escape))
        // The release of Esc never arrives. The next press is a new one.
        #expect(rules.answer(to: .press(.escape)) == .init(.pass))
        #expect(rules.answer(to: .release(.escape)) == .init(.pass))
    }

    // MARK: Copies and a slow main thread

    @Test("COPY-10: ⌘C and ⌘X are reported and pass", arguments: [TestKey.c, .x])
    mutating func copyKeys(key: TestKey) {
        #expect(rules.answer(to: .press(key, .command)) == .init(.pass, [.copyKeyPressed]))
        #expect(rules.answer(to: .hold(key, .command)) == .init(.pass))
        #expect(rules.answer(to: .press(key)) == .init(.pass))
    }

    @Test("A copy right after a paste keeps the order")
    mutating func copyWhileWaiting() {
        _ = rules.answer(to: .press(.v, .command))
        #expect(rules.answer(to: .press(.c, .command)) == .init(.sendKeptThenPass, [.copyKeyPressed]))
    }

    @Test("The list does not open when the user has already moved on")
    mutating func movedOnBeforeOpening() {
        _ = rules.answer(to: .press(.v, .command))
        _ = rules.holdTimeIsUp()
        _ = rules.answer(to: .press(.a))
        let opened = rules.listDidOpen(rowCount: 3)
        #expect(!opened)
    }

    @Test("Closing the list late does not cancel a new ⌘V")
    mutating func lateClose() {
        openList()
        _ = rules.answer(to: .release(.v, .command))
        _ = rules.answer(to: .press(.v, .command))
        rules.listDidClose()
        #expect(rules.phase == .waiting)
    }

    private mutating func openWithPress() {
        rules.opening = .press
        rules.isNewestCopyListed = true
    }

    private mutating func openList(rows: Int = 20) {
        _ = rules.answer(to: .press(.v, .command))
        _ = rules.holdTimeIsUp()
        let opened = rules.listDidOpen(rowCount: rows)
        #expect(opened)
    }
}
