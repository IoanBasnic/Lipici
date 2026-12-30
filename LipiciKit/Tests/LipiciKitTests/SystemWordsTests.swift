import Foundation
import Testing
@testable import LipiciKit

/// Uses a small file of its own, so the tests do not depend on the language and the version of this Mac.
@Suite("Words of System Settings")
final class SystemWordsTests {
    private let file = URL.temporaryDirectory.appending(path: "\(UUID()).loctable")

    init() throws {
        let words: [String: Any] = [
            "LocProvenance": ["en": "somewhere"],
            "en": ["ACCESSIBILITY": "Big Switch", "PASTEBOARD_ACCESS": "Paste"],
            "pl": ["ACCESSIBILITY": "Duży przełącznik"],
            "pt_BR": ["ACCESSIBILITY": "Botão grande"],
        ]
        try PropertyListSerialization.data(fromPropertyList: words, format: .binary, options: 0).write(to: file)
    }

    deinit {
        try? FileManager.default.removeItem(at: file)
    }

    @Test("LANG-6: a setting has the name in the language of the Mac, also when Lipici does not speak it", arguments: [
        (["pl-PL", "en"], "Duży przełącznik"), (["pt-BR"], "Botão grande"), (["en-RO", "pl-PL"], "Big Switch"),
        (["ja-JP"], "Big Switch"), (["ja-JP", "pl-PL"], "Duży przełącznik"), ([], "Big Switch"),
    ])
    func languages(languages: [String], name: String) {
        let words = SystemWords(file: file, languages: languages)
        #expect(SystemSetting.keyboard.name(words: words) == name)
    }

    @Test("LANG-6: a name that macOS does not have is shown in English")
    func missing() {
        let polish = SystemWords(file: file, languages: ["pl"])
        #expect(SystemSetting.clipboard.name(words: polish) == "Paste from Other Apps")
        let nothing = SystemWords(file: URL(filePath: "/nowhere"), languages: ["pl"])
        #expect(SystemSetting.clipboard.name(words: nothing) == "Paste from Other Apps")
    }

    @Test("LANG-6: this Mac has a file with the names", .enabled(if: (try? SystemWords.file.checkResourceIsReachable()) == true))
    func realFile() {
        let words = SystemWords(languages: ["en"])
        #expect(words["PASTEBOARD_ACCESS"] == "Paste from Other Apps")
        #expect(SystemWords(languages: ["ro-RO"])["PASTEBOARD_ACCESS"] == "Lipire din alte aplicații")
    }
}
