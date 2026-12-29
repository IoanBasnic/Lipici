import Foundation
import os

/// Keeps the main thread busy for a while, as a slow view or a slow call to the system would.
struct BusyMainThread {
    private let busy = OSAllocatedUnfairLock(initialState: false)

    var isBusy: Bool { busy.withLock { $0 } }

    /// Returns as soon as the main thread is blocked.
    static func start(for seconds: TimeInterval = 0.3) async -> BusyMainThread {
        let thread = BusyMainThread()
        Task { @MainActor in thread.block(for: seconds) }
        while !thread.isBusy { await Task.yield() }
        return thread
    }

    @MainActor
    private func block(for seconds: TimeInterval) {
        busy.withLock { $0 = true }
        Thread.sleep(forTimeInterval: seconds)
        busy.withLock { $0 = false }
    }
}
