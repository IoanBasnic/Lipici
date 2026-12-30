import AppKit
import Testing
@testable import LipiciKit

/// Copies and pastes texts in many languages, and compares every single character.
@Suite("Languages of the copies", .oneAtATime)
final class ScriptTests {
    static let texts = [
        "Ce mai faci, Ană? Ne vedem sâmbătă, în Țara Moților.",
        "Größe, Straße, Übermut – „gut“",
        "Où êtes-vous ? À l’hôtel, cœur léger.",
        "¿Mañana, señor? ¡Sí!",
        "Zażółć gęślą jaźń",
        "Καλημέρα, τι κάνεις;",
        "Привіт! Як справи? Їжак і ґанок",
        "שלום אנה, הפגישה עברה לשלוש. להתראות!",
        "مرحبا آنا، الاجتماع انتقل إلى الساعة ٣:٠٠",
        "می‌خواهم کتاب بخوانم",
        "नमस्ते, आप कैसे हैं? क्षत्रिय",
        "ภาษาไทยไม่มีช่องว่างระหว่างคำ",
        "明日の三時に湖で会いましょう。カタカナ",
        "我们明天三点见面，好吗？𠮷野家",
        "안녕하세요, 잘 지내세요?",
        "Բարեւ, გამარჯობა, ሰላም, ᓄᓇᕗᑦ",
        "👩‍👩‍👧‍👦 🇷🇴 👍🏽 ❤️ 1️⃣",
        // The same word twice: once with finished letters, and once with letters and separate marks.
        "é ș ü – e\u{301} s\u{326} u\u{308}",
        // Marks for the direction, a joiner, a soft hyphen, a narrow space and a byte order mark.
        "a\u{200E}b\u{200F}c\u{200D}d\u{AD}e\u{202F}f\u{FEFF}g",
        "\u{2068}isolated\u{2069} and\tthree\r\nlines\u{2028}with all kinds of ends\n",
    ]

    private let pasteboard = NSPasteboard.withUniqueName()

    deinit {
        pasteboard.releaseGlobally()
    }

    @Test("LANG-1: a text is pasted exactly as it was copied", arguments: texts)
    func roundTrip(text: String) async throws {
        let clipboard = Clipboard(name: pasteboard.name)
        copy(text)
        guard case .copy(let saved) = await clipboard.newChange() else {
            Issue.record("The text was not saved.")
            return
        }
        copy("Something else")
        await clipboard.put(saved)
        // Two texts can be equal for Swift and still have different characters. So the bytes are compared.
        #expect(pasteboard.data(forType: .string) == Data(text.utf8))
    }

    @Test("LANG-1: that is also true for a text from another device", arguments: texts)
    func fromOtherDevice(text: String) async throws {
        let device = TestOtherDevice()
        let clipboard = Clipboard(name: pasteboard.name, fetch: device.read)
        pasteboard.announce()
        _ = await clipboard.newChange()
        async let fetched = clipboard.fetchFromOtherDevice()
        try await waitUntil { device.isAsked }
        device.deliver(text)

        await clipboard.put(try #require(await fetched))
        #expect(pasteboard.data(forType: .string) == Data(text.utf8))
    }

    private func copy(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
}
