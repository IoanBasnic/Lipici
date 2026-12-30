import Foundation

/// What a copy is, prepared to be shown in one line.
enum CopyKind: Equatable, Sendable {
    /// A row has room for much less, so nobody misses the rest.
    static let longestLine = 200

    case text(String)
    case link(before: String, domain: String, after: String)
    case color(String, RGB, opacity: Double)
    /// The text is still on another device (DEV-3).
    case onItsWay

    init(_ copiedText: String) {
        let text = copiedText.trimmingCharacters(in: .whitespacesAndNewlines)
        self = Self.color(text) ?? Self.link(text) ?? .text(Self.oneLine(text))
    }

    static let onItsWayText = LocalizedStringResource.lipici("On its way…")

    /// The whole line as plain text. It is empty while the text is on its way.
    var line: String {
        switch self {
        case .text(let line): line
        case .link(let before, let domain, let after): before + domain + after
        case .color(let code, _, _): code
        case .onItsWay: ""
        }
    }

    /// Line breaks and groups of spaces become a single space.
    private static func oneLine(_ text: String) -> String {
        var line = ""
        var length = 0
        for character in text {
            if character.isWhitespace {
                guard line.last != " " else { continue }
                line.append(" ")
            } else {
                line.append(character)
            }
            length += 1
            if length == longestLine { break }
        }
        return line
    }

    /// Splits a web address around its domain (LIST-11).
    private static func link(_ text: String) -> CopyKind? {
        guard let scheme = text.prefixMatch(of: /https?:\/\//.ignoresCase()),
              !text.contains(where: \.isWhitespace) else { return nil }

        let rest = text[scheme.range.upperBound...]
        let server = rest.prefix { !"/?#".contains($0) }
        // A name before an @ is not the domain, even if it looks like one.
        let start = server.lastIndex(of: "@").map { server.index(after: $0) } ?? server.startIndex
        let domain = server[start...].prefix { $0 != ":" }
        guard !domain.isEmpty else { return nil }

        return .link(
            before: String(text[..<start]),
            domain: String(domain),
            after: String(text[domain.endIndex...].prefix(longestLine))
        )
    }

    /// Reads `#RGB`, `#RGBA`, `#RRGGBB` and `#RRGGBBAA` (LIST-12).
    private static func color(_ text: String) -> CopyKind? {
        let digits = text.dropFirst()
        guard text.first == "#", [3, 4, 6, 8].contains(digits.count),
              digits.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }

        // The short form is a shorter way to write doubled digits: #F63 means #FF6633.
        let longForm = digits.count < 6 ? digits.map { "\($0)\($0)" }.joined() : String(digits)
        guard let value = UInt32(longForm, radix: 16) else { return nil }
        let bytes = withUnsafeBytes(of: value.bigEndian, Array.init).suffix(longForm.count / 2)
        let parts = bytes.map { Double($0) / 255 }
        return .color(text, RGB(parts[0], parts[1], parts[2]), opacity: parts.count == 4 ? parts[3] : 1)
    }
}
