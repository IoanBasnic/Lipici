import Testing
@testable import LipiciKit

@Suite("Kinds of copies")
struct CopyKindTests {
    @Test("LIST-11: a web address is split around its domain")
    func link() {
        #expect(CopyKind("https://bakery.example/menu?day=friday#bread")
            == .link(before: "https://", domain: "bakery.example", after: "/menu?day=friday#bread"))
        #expect(CopyKind("http://bakery.example") == .link(before: "http://", domain: "bakery.example", after: ""))
        #expect(CopyKind("  https://bakery.example/menu\n")
            == .link(before: "https://", domain: "bakery.example", after: "/menu"))
        #expect(CopyKind("https://ana@bakery.example:8080/")
            == .link(before: "https://ana@", domain: "bakery.example", after: ":8080/"))
    }

    @Test("LIST-11: text that only contains an address stays text", arguments: [
        "See https://bakery.example/menu", "https://", "mailto:ana@bakery.example", "file:///tmp", "bakery", "https:// x",
    ])
    func noLink(text: String) {
        #expect(CopyKind(text) == .text(text))
    }

    @Test("LIST-12: colour codes with 3, 4, 6 and 8 digits get a swatch")
    func colorCodes() {
        #expect(CopyKind("#FF6B35") == .color("#FF6B35", RGB(1, 107.0 / 255, 53.0 / 255), opacity: 1))
        #expect(CopyKind("#fff") == .color("#fff", .white, opacity: 1))
        #expect(CopyKind("#0000") == .color("#0000", .black, opacity: 0))
        #expect(CopyKind("#ff000080") == .color("#ff000080", RGB(1, 0, 0), opacity: 128.0 / 255))
        #expect(CopyKind(" #FF6B35 \n") == .color("#FF6B35", RGB(1, 107.0 / 255, 53.0 / 255), opacity: 1))
    }

    @Test("LIST-12: other text with a # stays text", arguments: ["#", "#12", "#12345", "#ggg", "#FF6B35 orange", "FF6B35", "#１２３"])
    func noColorCode(text: String) {
        #expect(CopyKind(text) == .text(text))
    }

    @Test("LIST-4: the text is shown in one line")
    func oneLine() {
        #expect(CopyKind("  func paste() {\n\t\treturn\n  }\n") == .text("func paste() { return }"))
    }

    @Test("LIST-4: only the start of a long text is prepared, and quickly")
    func longText() {
        let text = String(repeating: "Water the plants. ", count: 25_000)
        let time = ContinuousClock().measure {
            guard case .text(let line) = CopyKind(text) else { return }
            #expect(line.count <= CopyKind.longestLine)
            #expect(line.hasPrefix("Water the plants. Water"))
        }
        #expect(time < .milliseconds(20))
    }
}
