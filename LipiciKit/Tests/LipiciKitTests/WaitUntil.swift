import Testing

struct TimeoutError: Error {}

/// Waits for a condition instead of a fixed time, so the tests are fast and do not depend on luck.
@MainActor
func waitUntil(_ limit: Duration = .seconds(2), _ condition: () -> Bool) async throws {
    let deadline = ContinuousClock.now + limit
    while !condition() {
        guard ContinuousClock.now < deadline else { throw TimeoutError() }
        try await Task.sleep(for: .milliseconds(2))
    }
}
