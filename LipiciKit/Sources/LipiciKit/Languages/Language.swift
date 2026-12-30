import Foundation

/// A language that Lipici speaks (LANG-3).
enum Language: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case romanian = "ro"
    case german = "de"
    case french = "fr"
    case spanish = "es"
    case italian = "it"

    var id: Self { self }
    var locale: Locale { Locale(identifier: rawValue) }

    /// The name in the language itself, so that everybody finds their own one.
    var name: String {
        (locale.localizedString(forLanguageCode: rawValue) ?? rawValue).capitalized(with: locale)
    }

    /// The first language of the Mac that Lipici speaks, and English when there is none (LANG-4).
    static func best(for languages: [String] = Locale.preferredLanguages) -> Language {
        Bundle.preferredLocalizations(from: allCases.map(\.rawValue), forPreferences: languages)
            .lazy.compactMap(Language.init).first ?? .english
    }

    /// Finds the words for a text that is not part of a view. Views do this by themselves.
    func text(_ text: LocalizedStringResource) -> String {
        var text = text
        text.locale = locale
        return String(localized: text)
    }
}
