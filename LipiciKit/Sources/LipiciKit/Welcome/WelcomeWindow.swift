import AppKit
import SwiftUI

/// Shows the welcome window, and forgets it when it closes.
@MainActor
final class WelcomeWindow: NSObject, NSWindowDelegate {
    private let app: AppController
    private var window: NSWindow?

    init(app: AppController) {
        self.app = app
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        // Lipici has no icon in the Dock, so a hidden window would be hard to find.
        window.orderFrontRegardless()
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
    }

    private func makeWindow() -> NSWindow {
        let model = WelcomeModel(system: .real(keyboard: app.keyboard, clipboard: app.clipboard)) { [weak self] in
            self?.app.finishSetup()
            self?.window?.close()
        }
        let window = NSWindow(contentViewController: NSHostingController(rootView: WelcomeView(model: model)))
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.title = "Welcome to Lipici"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }
}

private extension WelcomeModel.System {
    @MainActor
    static func real(keyboard: any Keyboard, clipboard: Clipboard) -> Self {
        Self(
            startKeyboard: { await keyboard.ensureRunning() },
            requestKeyboard: KeyboardAccess.request,
            clipboardAccess: { clipboard.access },
            readClipboard: { await clipboard.readForPermission() },
            open: { $0.open() },
            setOpensAtLogin: setOpensAtLogin
        )
    }

    @MainActor
    private static func setOpensAtLogin(_ isEnabled: Bool) {
        guard !LoginItem.setEnabled(isEnabled) else { return }
        let alert = NSAlert()
        alert.messageText = "macOS did not add Lipici to the login items."
        alert.informativeText = "You can switch it on in System Settings, under General and Login Items."
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Not Now")
        if alert.runModal() == .alertFirstButtonReturn { LoginItem.openSystemSettings() }
    }
}
