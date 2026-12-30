import CoreGraphics
import Testing
@testable import LipiciKit

@MainActor
@Suite("List")
struct ListModelTests {
    private let model = ListModel()
    private let resting = CGPoint(x: 100, y: 100)

    @Test("LIST-3: row 1 is selected when the list opens, also the second time")
    func firstRow() {
        model.show(.samples(5), pointer: resting)
        #expect(model.selection == 0)
        model.moveSelection(by: 3)
        model.show(.samples(5), pointer: resting)
        #expect(model.selection == 0)
    }

    @Test("LIST-4: the first nine rows have a number")
    func numbers() {
        let rows = [ListRow].samples(12)
        #expect(rows.prefix(9).map(\.number) == Array(1...9))
        #expect(rows.dropFirst(9).allSatisfy { $0.number == nil })
    }

    @Test("LIST-5: the selection stops at both ends")
    func ends() {
        model.show(.samples(3), pointer: resting)
        model.moveSelection(by: -1)
        #expect(model.selection == 0)
        for _ in 1...10 { model.moveSelection(by: 1) }
        #expect(model.selection == 2)
    }

    @Test("LIST-8: a resting pointer does not change the selection")
    func restingPointer() {
        model.show(.samples(5), pointer: resting)
        model.pointerMoved(to: resting, over: 3)
        #expect(model.selection == 0)
    }

    @Test("LIST-8: a moving pointer selects, and then rests again")
    func movingPointer() {
        model.show(.samples(5), pointer: resting)
        model.pointerMoved(to: CGPoint(x: 101, y: 90), over: 3)
        #expect(model.selection == 3)
        // The arrow keys scroll another row under the pointer, which has not moved.
        model.moveSelection(by: 1)
        model.pointerMoved(to: CGPoint(x: 101, y: 90), over: 2)
        #expect(model.selection == 4)
    }

    @Test("LIST-14: an empty list has no selected row and moving does nothing")
    func empty() {
        model.show([], pointer: resting)
        model.moveSelection(by: 1)
        #expect(model.selectedRow == nil)
        #expect(model.row(number: 1) == nil)
    }

    @Test("LIST-16: VoiceOver says the text, the app and the age, and which copy is the newest")
    func spokenText() {
        let rows = [ListRow].samples(2)
        #expect(rows[0].spokenText == "Text 1, App 0, just now, latest")
        #expect(rows[1].spokenText == "Text 2, App 1, just now")
    }

    @Test("LIST-17: exactly one row has the chip")
    func oneChip() {
        #expect([ListRow].samples(5).map(\.isLatest) == [true, false, false, false, false])
        #expect([ListRow].samples(5, latest: 2).map(\.isLatest) == [false, false, true, false, false])
    }

    @Test("DEV-7: a text is filled into its own row, and nothing else changes")
    func fill() {
        let rows = [ListRow].samples(3)
        model.show(rows, pointer: resting)
        model.moveSelection(by: 2)
        let filled = ListRow(
            item: HistoryItem(id: rows[1].id, copy: Copy(text: "New"), app: .otherDevice, date: .now),
            index: 1, isLatest: false, look: rows[1].look, language: .english
        )
        model.fill(filled)
        #expect(model.rows == [rows[0], filled, rows[2]])
        #expect(model.selection == 2)

        model.fill([ListRow].samples(1)[0])
        #expect(model.rows == [rows[0], filled, rows[2]], "a row of another list changes nothing")
    }

    @Test("LIST-7: a number finds its row, and only if it exists")
    func rowByNumber() {
        let rows = [ListRow].samples(3)
        model.show(rows, pointer: resting)
        #expect(model.row(number: 3) == rows[2])
        #expect(model.row(number: 4) == nil)
        #expect(model.row(number: 0) == nil)
    }
}
