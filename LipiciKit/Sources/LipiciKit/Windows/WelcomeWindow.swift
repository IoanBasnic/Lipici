import AppKit
import SwiftUI

extension NSWindow {
    /// The window that explains the permissions.
    static func welcome(
        for app: AppController, preferences: Preferences, onStart: @escaping () -> Void = {}
    ) -> NSWindow {
        let system = WelcomeModel.System.real(keyboard: app.keyboard, clipboard: app.clipboard) { isEnabled in
            if !LoginItem.setEnabled(isEnabled) { explainLoginItem(in: preferences.language) }
        }
        let model = WelcomeModel(system: system, onStart: onStart)
        let window = SmallWindow(
            title: { preferences.language.text(.lipici("Welcome to Lipici")) },
            content: NSHostingController(rootView: WelcomeView(model: model).speaksLanguage(of: preferences))
        )
        // The same words stand in the window, much larger.
        window.titleVisibility = .hidden
        return window
    }

    private static func explainLoginItem(in language: Language) {
        let alert = NSAlert()
        alert.messageText = language.text(.lipici("macOS did not add Lipici to the login items."))
        alert.informativeText = language.text(.lipici("You can switch it on in System Settings."))
        alert.addButton(withTitle: language.text(.lipici("Open System Settings")))
        alert.addButton(withTitle: language.text(.lipici("Not Now")))
        if alert.runModal() == .alertFirstButtonReturn { LoginItem.openSystemSettings() }
    }
}

private extension WelcomeModel.System {
    @MainActor
    static func real(
        keyboard: any Keyboard, clipboard: Clipboard, setOpensAtLogin: @escaping @MainActor (Bool) -> Void
    ) -> Self {
        Self(
            startKeyboard: { await keyboard.ensureRunning() },
            requestKeyboard: KeyboardAccess.request,
            clipboardAccess: { clipboard.access },
            readClipboard: { await clipboard.readForPermission() },
            open: { $0.open() },
            setOpensAtLogin: setOpensAtLogin
        )
    }
}
