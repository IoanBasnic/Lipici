/// Finds out which app a copy came from (COPY-10).
@MainActor
final class SourceTracker {
    /// How long a press of ⌘C counts. Longer than any normal copy takes to arrive.
    private static let pressIsValidFor = Duration.seconds(1)

    private let frontmostApp: () -> SourceApp?
    private let now: () -> ContinuousClock.Instant
    private var lastPress: (app: SourceApp, time: ContinuousClock.Instant)?

    init(
        frontmostApp: @escaping () -> SourceApp? = { .frontmost },
        now: @escaping () -> ContinuousClock.Instant = { .now }
    ) {
        self.frontmostApp = frontmostApp
        self.now = now
    }

    func copyKeyPressed() {
        lastPress = frontmostApp().map { ($0, now()) }
    }

    /// Returns the source of the copy that was just noticed.
    func takeSource() -> SourceApp {
        defer { lastPress = nil }
        if let lastPress, now() - lastPress.time < Self.pressIsValidFor { return lastPress.app }
        return frontmostApp() ?? .unknown
    }
}
