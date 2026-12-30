import AppKit
import os

/// A device that only exists in the tests. Its text arrives when the test says so.
final class TestOtherDevice: Sendable {
    typealias Content = [NSPasteboard.PasteboardType: Data]

    private let waiting = OSAllocatedUnfairLock<[CheckedContinuation<Content, Never>]>(initialState: [])
    private let asked = OSAllocatedUnfairLock<[NSPasteboard.PasteboardType]>(initialState: [])

    /// Whether somebody waits for a text right now.
    var isAsked: Bool { waiting.withLock { !$0.isEmpty } }
    /// All kinds of content that somebody has asked for so far.
    var askedTypes: [NSPasteboard.PasteboardType] { asked.withLock { $0 } }

    @Sendable
    func read(_ types: [NSPasteboard.PasteboardType]) async -> Content {
        asked.withLock { $0 += types }
        return await withCheckedContinuation { continuation in waiting.withLock { $0.append(continuation) } }
    }

    func deliver(_ text: String, _ formats: Content = [:]) {
        answer(formats.merging([.string: Data(text.utf8)]) { $1 })
    }

    /// The device is gone, or somebody has copied something else on it.
    func fail() { answer([:]) }

    private func answer(_ content: Content) {
        let all = waiting.withLock { all in
            defer { all = [] }
            return all
        }
        all.forEach { $0.resume(returning: content) }
    }
}

extension NSPasteboard {
    /// What macOS puts on the clipboard when something was copied on another device: the kinds, but not the content.
    func announce(_ types: [PasteboardType] = [.string]) {
        clearContents()
        // Nobody may take this text for the real one.
        for type in types { setData(Data("still on the other device".utf8), forType: type) }
        setData(Data(), forType: .init("com.apple.is-remote-clipboard"))
    }
}
