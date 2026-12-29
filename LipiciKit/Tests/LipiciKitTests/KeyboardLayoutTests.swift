import Carbon.HIToolbox
import Testing
@testable import LipiciKit

/// Goes through the keyboard layouts that come with this Mac. It does not change the current one.
@MainActor
@Suite("Keyboard layouts")
struct KeyboardLayoutTests {
    @Test("KEY-7: ⌘V, ⌘C and ⌘X are found on every keyboard layout")
    func everyLayout() throws {
        let layouts = try Self.installedLayouts()
        try #require(layouts.count > 50)

        for layout in layouts {
            let events = (0..<UInt16(51)).map { code in
                KeyEvent(.keyDown(isRepeat: false), keyCode: code, modifiers: .command, letter: layout.letter(code))
            }
            let pasteKeys = events.filter(\.isPasteShortcut)
            let copyKeys = events.filter(\.isCopyShortcut)
            #expect(pasteKeys.count == 1, "\(layout.name): \(pasteKeys.map(\.keyCode))")
            #expect(copyKeys.count >= 2, "\(layout.name): \(copyKeys.map(\.keyCode))")
        }
    }

    private struct Layout {
        let name: String
        let data: Data

        /// The letter a key types while ⌘ is down.
        func letter(_ code: UInt16) -> Character? {
            var deadKeys: UInt32 = 0
            var length = 0
            var characters = [UniChar](repeating: 0, count: 4)
            let status = data.withUnsafeBytes { bytes in
                UCKeyTranslate(
                    bytes.bindMemory(to: UCKeyboardLayout.self).baseAddress, code, UInt16(kUCKeyActionDown),
                    UInt32(cmdKey >> 8), UInt32(LMGetKbdType()), OptionBits(kUCKeyTranslateNoDeadKeysBit),
                    &deadKeys, characters.count, &length, &characters
                )
            }
            guard status == noErr else { return nil }
            return String(decoding: characters.prefix(length), as: UTF16.self).lowercased().first
        }
    }

    private static func installedLayouts() throws -> [Layout] {
        let filter = [kTISPropertyInputSourceType as String: kTISTypeKeyboardLayout as String] as CFDictionary
        let sources = try #require(TISCreateInputSourceList(filter, true)?.takeRetainedValue() as? [TISInputSource])
        return sources.compactMap { source in
            guard let data = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData),
                  let name = TISGetInputSourceProperty(source, kTISPropertyLocalizedName) else { return nil }
            return Layout(
                name: Unmanaged<CFString>.fromOpaque(name).takeUnretainedValue() as String,
                data: Unmanaged<CFData>.fromOpaque(data).takeUnretainedValue() as Data
            )
        }
    }
}
