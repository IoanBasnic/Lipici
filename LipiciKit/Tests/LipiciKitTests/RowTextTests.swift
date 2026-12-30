import AppKit
import SwiftUI
import Testing
@testable import LipiciKit

@MainActor
@Suite("Text in a row")
struct RowTextTests {
    nonisolated static let hebrew = "שלום אנה, הפגישה עברה לשלוש!"
    nonisolated static let arabic = "مرحبا آنا، الاجتماع انتقل إلى الثالثة!"
    nonisolated static let english = "Water the plants!"

    @Test("LANG-2: a text has its own direction", arguments: [(hebrew, true), (arabic, true), (english, false)])
    func direction(words: String, isRightToLeft: Bool) throws {
        // Invisible marks force a direction. With the right one, the row must look the same as without a mark.
        let plain = try picture(of: words, width: 400)
        let leftToRight = try picture(of: "\u{2066}\(words)\u{2069}", width: 400)
        let rightToLeft = try picture(of: "\u{2067}\(words)\u{2069}", width: 400)
        #expect(plain == (isRightToLeft ? rightToLeft : leftToRight))
        #expect(leftToRight != rightToLeft)
    }

    @Test("LANG-2: a long text is cut off at its end, and the beginning stays", arguments: [hebrew, arabic, english])
    func cutOff(words: String) throws {
        let row = try picture(of: words, width: 90)
        let looksLikeABeginning = try (1..<words.count).contains {
            try picture(of: words.prefix($0) + "…", width: 90) == row
        }
        #expect(looksLikeABeginning)
    }

    @Test("LANG-9: app, age and chip have room for each other in every language", arguments: Language.allCases)
    func secondLine(language: Language) throws {
        let age = language.text(Age.text(from: .now - 20 * 86400, to: .now))
        let line = width("Visual Studio Code · \(age)", .subheadline)
        let chip = width(language.text(.lipici("Latest")), .caption1, isBold: true) + 12
        // Everything of a row that comes before and after its texts.
        let room = ListMetrics.width - 2 * ListMetrics.padding - 10 - 24 - ListMetrics.iconSize - 19
        #expect(line + 6 + chip <= room, "\(age), \(line + 6 + chip) of \(room) points")
    }

    private func picture(of text: some StringProtocol, width: Double) throws -> Data {
        let view = RowText(kind: CopyKind(String(text))).lineLimit(1).frame(width: width, alignment: .leading)
        let image = try #require(ImageRenderer(content: view).cgImage)
        return try #require(NSBitmapImageRep(cgImage: image).tiffRepresentation)
    }

    private func width(_ text: String, _ style: NSFont.TextStyle, isBold: Bool = false) -> Double {
        let size = NSFont.preferredFont(forTextStyle: style).pointSize
        let font = isBold ? NSFont.boldSystemFont(ofSize: size) : .systemFont(ofSize: size)
        return NSAttributedString(string: text, attributes: [.font: font]).size().width
    }
}
