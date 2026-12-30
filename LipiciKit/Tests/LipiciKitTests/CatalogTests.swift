import Foundation
import Testing
@testable import LipiciKit

/// Reads the file with all texts of Lipici.
@Suite("Texts of Lipici")
struct CatalogTests {
    private let texts: [String: Catalog.Entry]
    /// All languages except English, which is the text in the code.
    private let translations = Language.allCases.filter { $0 != .english }

    init() throws {
        let file = Self.project.appending(path: "LipiciKit/Sources/LipiciKit/Languages/Localizable.xcstrings")
        texts = try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: file)).strings
    }

    private static let project = URL(filePath: #filePath).deletingLastPathComponent()
        .appending(path: "../../..").standardizedFileURL

    @Test("LANG-7: every text exists in every language")
    func complete() {
        #expect(texts.count > 30)
        for (text, entry) in texts {
            for language in translations {
                let words = entry.words(in: language)
                #expect(!words.isEmpty, "\(text) is missing in \(language)")
                #expect(words.allSatisfy { !$0.isEmpty }, "\(text) is empty in \(language)")
            }
            #expect(entry.comment?.isEmpty == false, "\(text) says nothing about where it is shown")
        }
    }

    @Test("LANG-7: a translation has the same gaps for numbers and names")
    func gaps() {
        for (text, entry) in texts {
            for language in translations {
                for words in entry.words(in: language) where !entry.isPlural(in: language) {
                    #expect(gaps(in: words) == gaps(in: text), "\(text) in \(language)")
                }
            }
        }
    }

    @Test("LANG-8: a number has all the plural forms that the language needs")
    func pluralForms() {
        for (text, entry) in texts where text.contains("days") {
            #expect(entry.forms(in: .english) == ["one", "other"])
            #expect(entry.forms(in: .romanian) == ["one", "few", "other"], "o zi, 4 zile, 20 de zile")
            for language in [Language.german, .french, .spanish, .italian] {
                #expect(entry.forms(in: language) == ["one", "other"], "\(language)")
            }
        }
    }

    @Test("LANG-7: the texts use the right signs of each language")
    func signs() {
        for (text, entry) in texts {
            for language in translations {
                for words in entry.words(in: language) {
                    #expect(!words.contains(where: "\"'".contains), "straight quotes: \(words)")
                    #expect(!words.contains("..."), "three dots instead of one sign: \(words)")
                    #expect(words.hasSuffix(".") || !text.hasSuffix("."), "the full stop is missing: \(words)")
                    // The letters ş and ţ look almost right, but they are Turkish.
                    if language == .romanian { #expect(!words.contains(where: "şţŞŢ".contains), "\(words)") }
                }
            }
        }
    }

    @Test("LANG-3: the app tells macOS the same languages")
    func appLanguages() throws {
        let info = try Data(contentsOf: Self.project.appending(path: "Config/Info.plist"))
        let list = try PropertyListSerialization.propertyList(from: info, format: nil) as? [String: Any]
        #expect(list?["CFBundleLocalizations"] as? [String] == Language.allCases.map(\.rawValue))
    }

    @Test("LANG-7: the texts are found in every language when Lipici runs", arguments: Language.allCases)
    func lookup(language: Language) {
        for (text, entry) in texts where !text.contains("%") {
            let expected = language == .english ? text : entry.words(in: language).first
            #expect(language.text(LocalizedStringResource(String.LocalizationValue(text), bundle: LocalizedStringResource.lipici("").bundle)) == expected)
        }
    }

    private func gaps(in text: String) -> [String] {
        text.matches(of: /%(\d\$)?(lld|@)/).map { String($0.output.0) }.sorted()
    }
}

/// The parts of a String Catalog that the tests look at.
private struct Catalog: Decodable {
    struct Unit: Decodable { let value: String }
    struct Form: Decodable { let stringUnit: Unit }
    struct Variations: Decodable { let plural: [String: Form] }
    struct Localization: Decodable {
        let stringUnit: Unit?
        let variations: Variations?
    }

    struct Entry: Decodable {
        let comment: String?
        let localizations: [String: Localization]?

        func words(in language: Language) -> [String] {
            let localization = localizations?[language.rawValue]
            return [localization?.stringUnit?.value].compactMap(\.self)
                + (localization?.variations?.plural.values.map(\.stringUnit.value) ?? [])
        }

        func isPlural(in language: Language) -> Bool { localizations?[language.rawValue]?.variations != nil }

        func forms(in language: Language) -> Set<String> {
            Set(localizations?[language.rawValue]?.variations?.plural.keys.map(\.self) ?? [])
        }
    }

    let strings: [String: Entry]
}
