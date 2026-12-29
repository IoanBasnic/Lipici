import Testing
@testable import LipiciKit

@MainActor
@Suite("Welcome")
struct WelcomeModelTests {
    private let mac = TestMac()

    @Test("START-2: Start waits for both permissions")
    func bothPermissions() async {
        let model = mac.makeModel()
        await model.refresh()
        #expect(model.keyboard == .missing)
        #expect(model.clipboard == .missing)
        #expect(!model.canStart)

        mac.keyboardAllowed = true
        await model.refresh()
        #expect(model.keyboard == .allowed)
        #expect(!model.canStart)

        mac.clipboard = .allowed
        await model.refresh()
        #expect(model.canStart)
    }

    @Test("START-4: a permission that is taken away again is noticed")
    func takenAway() async {
        mac.keyboardAllowed = true
        mac.clipboard = .allowed
        let model = mac.makeModel()
        await model.refresh()
        #expect(model.canStart)
        mac.keyboardAllowed = false
        await model.refresh()
        #expect(!model.canStart)
    }

    @Test("START-2: the first click on the clipboard button lets macOS ask")
    func macOSAsks() async {
        // macOS 27 shows an alert, and afterwards the setting appears in System Settings.
        mac.stateAfterReading = .asksEveryTime
        let model = mac.makeModel()
        await model.allowClipboard()
        #expect(mac.reads == 1)
        #expect(model.clipboard == .needsSettings)
        #expect(mac.opened.isEmpty)

        await model.allowClipboard()
        #expect(mac.reads == 1, "a second alert would not help")
        #expect(mac.opened == [.clipboard])

        mac.clipboard = .allowed
        await model.refresh()
        #expect(model.clipboard == .allowed)
    }

    @Test("START-2: a macOS that never asks needs one click")
    func macOSNeverAsks() async {
        let model = mac.makeModel()
        await model.allowClipboard()
        #expect(model.clipboard == .allowed)
        #expect(mac.opened.isEmpty)
    }

    @Test("START-2: a blocked clipboard leads to System Settings")
    func blocked() async {
        mac.clipboard = .denied
        let model = mac.makeModel()
        await model.refresh()
        #expect(model.clipboard == .needsSettings)
        await model.allowClipboard()
        #expect(mac.reads == 0)
        #expect(mac.opened == [.clipboard])
    }

    @Test("START-2: the keyboard button asks macOS and opens System Settings")
    func keyboardButton() {
        let model = mac.makeModel()
        model.allowKeyboard()
        #expect(mac.keyboardRequests == 1)
        #expect(mac.opened == [.keyboard])
    }

    @Test("START-5: opening at login is on at first and takes effect with Start", arguments: [true, false])
    func openAtLogin(isWanted: Bool) {
        let model = mac.makeModel()
        #expect(model.opensAtLogin)
        #expect(mac.opensAtLogin == nil, "nothing happens before Start")
        model.opensAtLogin = isWanted
        model.start()
        #expect(mac.opensAtLogin == isWanted)
        #expect(mac.starts == 1)
    }

    /// Stands in for macOS and its settings.
    @MainActor
    private final class TestMac {
        var keyboardAllowed = false
        var clipboard = ClipboardAccess.undecided
        var stateAfterReading = ClipboardAccess.undecided
        var reads = 0
        var keyboardRequests = 0
        var opened: [SystemSetting] = []
        var opensAtLogin: Bool?
        var starts = 0

        func makeModel() -> WelcomeModel {
            WelcomeModel(system: WelcomeModel.System(
                startKeyboard: { self.keyboardAllowed },
                requestKeyboard: { self.keyboardRequests += 1 },
                clipboardAccess: { self.clipboard },
                readClipboard: {
                    self.reads += 1
                    self.clipboard = self.stateAfterReading
                },
                open: { self.opened.append($0) },
                setOpensAtLogin: { self.opensAtLogin = $0 }
            )) { self.starts += 1 }
        }
    }
}
