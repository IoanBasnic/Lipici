import AppKit
import SwiftUI

extension NSWindow {
    /// The window with the settings (SET-1).
    static func settings(for preferences: Preferences) -> NSWindow {
        SmallWindow(
            title: { preferences.language.text(.lipici("Lipici Settings")) },
            content: NSHostingController(
                rootView: SettingsView(preferences: preferences).speaksLanguage(of: preferences)
            )
        )
    }
}
