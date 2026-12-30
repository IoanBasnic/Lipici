import Foundation
import Testing
@testable import LipiciKit

@Suite("Names of settings")
struct SettingNamesTests {
    @Test("START-3: the name of the keyboard setting fits the version of macOS", arguments: [
        (14, 0, "Accessibility"), (15, 7, "Accessibility"), (26, 4, "Accessibility"),
        (27, 0, "Device Control and Data Access"), (27, 2, "Device Control and Data Access"),
        (27, 3, "System & App Protection Override"), (28, 0, "System & App Protection Override"),
    ])
    func keyboardSetting(major: Int, minor: Int, name: String) {
        let version = OperatingSystemVersion(majorVersion: major, minorVersion: minor, patchVersion: 1)
        #expect(SystemSetting.keyboard.name(on: version, words: nil) == name)
    }

    @Test("START-3: the clipboard setting has one name")
    func clipboardSetting() {
        let version = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        #expect(SystemSetting.clipboard.name(on: version, words: nil) == "Paste from Other Apps")
    }

    @Test("START-2: every setting has an address that System Settings understands")
    func addresses() {
        for setting in [SystemSetting.keyboard, .clipboard] {
            #expect(setting.url?.scheme == "x-apple.systempreferences")
        }
    }
}
