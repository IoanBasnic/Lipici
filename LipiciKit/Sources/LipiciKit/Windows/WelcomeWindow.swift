import AppKit
import SwiftUI

extension NSWindow {
    /// The window that explains the permissions.
    static func welcome(for app: AppController, onStart: @escaping () -> Void) -> NSWindow {
        let model = WelcomeModel(system: .real(keyboard: app.keyboard, clipboard: app.clipboard), onStart: onStart)
        let window = SmallWindow(
            title: "Welcome to Lipici", content: NSHostingController(rootView: WelcomeView(model: model))
        )
        // The same words stand in the window, much larger.
        window.titleVisibility = .hidden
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
