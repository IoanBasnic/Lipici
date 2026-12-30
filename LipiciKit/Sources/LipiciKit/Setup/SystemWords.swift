import Foundation

/// The words that System Settings shows on this Mac (LANG-6).
///
/// They change with the language and with the version of macOS. So they are read from the file of System Settings,
/// and that works for languages too that Lipici does not speak.
struct SystemWords: Sendable {
    private static let file = URL(filePath: """
        /System/Library/ExtensionKit/Extensions/SecurityPrivacyExtension.appex/Contents/Resources/Localizable.loctable
        """)

    /// The words of this Mac. The file is large, so it is read only once.
    static let current = SystemWords()

    static var isOnThisMac: Bool { FileManager.default.isReadableFile(atPath: file.path(percentEncoded: false)) }

    /// System Settings uses the languages of the Mac, also when Lipici speaks another one.
    private static var macLanguages: [String] {
        let global = UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain)
        return global?["AppleLanguages"] as? [String] ?? Locale.preferredLanguages
    }

    private let words: [String: String]

    init(file: URL = Self.file, languages: [String] = Self.macLanguages) {
        let content = try? PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil)
        let tables = content as? [String: [String: Any]] ?? [:]
        let best = Bundle.preferredLocalizations(from: tables.keys.sorted(), forPreferences: languages).first
        words = best.flatMap { tables[$0] }?.compactMapValues { $0 as? String } ?? [:]
    }

    subscript(key: String) -> String? { words[key] }
}
