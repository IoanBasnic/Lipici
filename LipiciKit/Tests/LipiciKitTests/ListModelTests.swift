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

    @Test("LIST-16: VoiceOver says the text, the app and the age")
    func spokenText() {
        #expect([ListRow].samples(2)[1].spokenText == "Text 2, App 1, just now")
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
