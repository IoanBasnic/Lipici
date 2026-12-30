import Testing

/// Lets only one test at a time use the clipboard code of macOS.
///
/// `NSPasteboard` breaks when two threads use it at the same time, even with two different clipboards.
/// Lipici has a single thread for it, but tests that run side by side would have many.
struct OneAtATime: SuiteTrait, TestTrait, TestScoping {
    private static let turns = Turns()

    let isRecursive = true

    func provideScope(
        for test: Test, testCase: Test.Case?, performing function: @Sendable () async throws -> Void
    ) async throws {
        await Self.turns.begin()
        var failure: (any Error)?
        do { try await function() } catch { failure = error }
        // The app of this test may be in the middle of its last look at the clipboard.
        try? await Task.sleep(for: .milliseconds(5))
        await Self.turns.end()
        if let failure { throw failure }
    }
}

extension Trait where Self == OneAtATime {
    static var oneAtATime: Self { Self() }
}

/// Tests that wait for their turn, in the order in which they came.
private actor Turns {
    private var isTaken = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    func begin() async {
        guard isTaken else { return isTaken = true }
        await withCheckedContinuation { waiting.append($0) }
    }

    func end() {
        guard waiting.isEmpty else { return waiting.removeFirst().resume() }
        isTaken = false
    }
}
