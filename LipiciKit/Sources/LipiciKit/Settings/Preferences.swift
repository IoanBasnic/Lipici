import Foundation
import Observation

/// What you chose in the settings window. This is kept on disk, and your copies never are (SET-9).
@MainActor
@Observable
final class Preferences {
    static let lengths = 5...50
    static let defaultLength = 20

    private enum Key {
        static let opening = "opening"
        static let listLength = "listLength"
        static let savesOtherDevices = "savesOtherDevices"
    }

    var opening: ListOpening {
        didSet {
            defaults.set(opening.rawValue, forKey: Key.opening)
            onChange()
        }
    }

    /// How many copies the list has. A number that is too small or too large is corrected (SET-7).
    var listLength: Int {
        get { validLength }
        set {
            validLength = Self.valid(newValue)
            defaults.set(validLength, forKey: Key.listLength)
            onChange()
        }
    }

    /// Whether copies from an iPhone, an iPad or another Mac are in the list (DEV-9).
    var savesOtherDevices: Bool {
        didSet {
            defaults.set(savesOtherDevices, forKey: Key.savesOtherDevices)
            onChange()
        }
    }

    /// Called after every change, so that it works at once.
    @ObservationIgnored var onChange: () -> Void = {}

    private var validLength: Int
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        opening = defaults.string(forKey: Key.opening).flatMap(ListOpening.init) ?? .hold
        savesOtherDevices = defaults.object(forKey: Key.savesOtherDevices) as? Bool ?? true
        validLength = (defaults.object(forKey: Key.listLength) as? Int).map(Self.valid) ?? Self.defaultLength
    }

    private static func valid(_ length: Int) -> Int {
        min(max(length, lengths.lowerBound), lengths.upperBound)
    }
}
