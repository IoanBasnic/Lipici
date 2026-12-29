import Foundation

/// Remembers that the setup was finished. Besides this, only your settings are stored on disk.
struct SetupRecord {
    private static let key = "setupFinished"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var isFinished: Bool { defaults.bool(forKey: Self.key) }

    func finish() { defaults.set(true, forKey: Self.key) }
}
