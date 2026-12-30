import Foundation
import Testing
@testable import LipiciKit

@MainActor
@Suite("History")
struct HistoryTests {
    private let history = History()
    private let chat = SourceApp(id: "example.chat", name: "Chat", url: nil)
    private let notes = SourceApp(id: "example.notes", name: "Notebook", url: nil)

    @Test("COPY-8: the newest item is first, and the 21st pushes out the oldest")
    func limit() {
        for number in 1...21 { history.add(Copy(text: "Text \(number)"), from: chat) }
        #expect(history.items.count == 20)
        #expect(history.items.first?.copy?.text == "Text 21")
        #expect(history.items.last?.copy?.text == "Text 2")
    }

    @Test("SET-7: the history is as long as the setting says")
    func otherLimit() {
        history.limit = 5
        for number in 1...8 { history.add(Copy(text: "Text \(number)"), from: chat) }
        #expect(history.items.map(\.copy?.text) == ["Text 8", "Text 7", "Text 6", "Text 5", "Text 4"])
        history.limit = 50
        for number in 9...60 { history.add(Copy(text: "Text \(number)"), from: chat) }
        #expect(history.items.count == 50)
    }

    @Test("SET-8: a shorter list loses its oldest copies at once")
    func shorter() {
        for number in 1...20 { history.add(Copy(text: "Text \(number)"), from: chat) }
        history.limit = 7
        #expect(history.items.count == 7)
        #expect(history.items.first?.copy?.text == "Text 20")
        #expect(history.items.last?.copy?.text == "Text 14")
    }

    @Test("COPY-9: the same text again moves to the top with its new source and time")
    func duplicate() {
        let earlier = Date(timeIntervalSince1970: 0)
        history.add(Copy(text: "Lunch with Ana"), from: chat, at: earlier)
        history.add(Copy(text: "Water the plants"), from: chat, at: earlier)
        history.add(Copy(text: "Lunch with Ana"), from: notes, at: earlier + 60)

        #expect(history.items.map(\.copy?.text) == ["Lunch with Ana", "Water the plants"])
        #expect(history.items[0].app == notes)
        #expect(history.items[0].date == earlier + 60)
    }

    @Test("COPY-9: texts that differ only in case or spaces are different")
    func almostTheSame() {
        for text in ["Ana", "ana", "Ana "] { history.add(Copy(text: text), from: chat) }
        #expect(history.items.count == 3)
    }

    @Test("LIST-10: a picked item moves to the top and keeps its source and time")
    func moveToTop() throws {
        for text in ["one", "two", "three"] { history.add(Copy(text: text), from: chat) }
        let picked = try #require(history.items.last)
        history.moveToTop(picked.id)
        #expect(history.items.map(\.copy?.text) == ["one", "three", "two"])
        #expect(history.items[0] == picked)

        history.moveToTop(UUID())
        #expect(history.items.count == 3, "an item that is gone changes nothing")
    }

    @Test("COPY-13: Clear removes everything")
    func clear() {
        history.add(Copy(text: "one"), from: chat)
        history.clear()
        #expect(history.items.isEmpty)
        #expect(history.latestID == nil)
    }

    @Test("LIST-17: the newest copy stays the newest when an older item is picked")
    func latest() throws {
        for text in ["one", "two", "three"] { history.add(Copy(text: text), from: chat) }
        #expect(history.latestID == history.items[0].id)

        let older = try #require(history.items.last)
        history.moveToTop(older.id)
        #expect(history.items.map(\.copy?.text) == ["one", "three", "two"])
        #expect(history.latestID == history.items[1].id, "three was copied last")

        history.add(Copy(text: "two"), from: notes)
        #expect(history.latestID == history.items[0].id, "copying again counts as new")
    }

    @Test("DEV-3: a reserved row is the newest one, and its text comes later")
    func reserve() {
        let earlier = Date(timeIntervalSince1970: 0)
        history.add(Copy(text: "one"), from: chat, at: earlier)
        let id = history.reserveRow(for: .otherDevice, at: earlier + 60)
        #expect(history.items.map(\.copy?.text) == [nil, "one"])
        #expect(history.latestID == id)

        history.fillRow(id, with: Copy(text: "two"))
        #expect(history.items.map(\.copy?.text) == ["two", "one"])
        #expect(history.items[0].id == id)
        #expect(history.items[0].date == earlier + 60, "the time of the copy, and not of its arrival")
        #expect(history.latestID == id)

        history.fillRow(id, with: nil)
        #expect(history.items.count == 2, "a row with a text is not a reserved one any more")
    }

    @Test("DEV-6: a reserved row without a text leaves, and the oldest copy is still there")
    func reserveInVain() {
        history.limit = 5
        for number in 1...5 { history.add(Copy(text: "Text \(number)"), from: chat) }
        let id = history.reserveRow(for: .otherDevice)
        history.fillRow(id, with: nil)
        #expect(history.items.map(\.copy?.text) == ["Text 5", "Text 4", "Text 3", "Text 2", "Text 1"])
        #expect(history.latestID == history.items[0].id)
    }

    @Test("COPY-8, COPY-9: a text that arrives counts for the limit and replaces the same text")
    func fillCounts() {
        history.limit = 5
        for number in 1...5 { history.add(Copy(text: "Text \(number)"), from: chat) }
        history.fillRow(history.reserveRow(for: .otherDevice), with: Copy(text: "Text 6"))
        #expect(history.items.map(\.copy?.text) == ["Text 6", "Text 5", "Text 4", "Text 3", "Text 2"])
        history.fillRow(history.reserveRow(for: .otherDevice), with: Copy(text: "Text 3"))
        #expect(history.items.map(\.copy?.text) == ["Text 3", "Text 6", "Text 5", "Text 4", "Text 2"])
        #expect(history.items[0].app == .otherDevice)
    }

    @Test("DEV-6: there is never more than one reserved row, and a row that is gone cannot be filled")
    func reserveTwice() {
        let first = history.reserveRow(for: .otherDevice)
        let second = history.reserveRow(for: .otherDevice)
        #expect(history.items.map(\.id) == [second])
        history.fillRow(first, with: Copy(text: "too late"))
        history.fillRow(first, with: nil)
        #expect(history.items.map(\.id) == [second])
        history.add(Copy(text: "one"), from: chat)
        #expect(history.items.map(\.copy?.text) == ["one"], "something else is on the clipboard now")
    }
}
