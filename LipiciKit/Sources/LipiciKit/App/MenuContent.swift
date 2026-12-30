import SwiftUI

/// The menu of the menu bar icon (START-6).
struct MenuContent: View {
    let app: AppController

    var body: some View {
        Group {
            if app.isSetupNeeded {
                Button(.lipici("Finish Setup…"), action: app.openSetup)
                Divider()
            }
            Button(app.isPaused ? .lipici("Resume") : .lipici("Pause")) { app.isPaused.toggle() }
            Button(.lipici("Clear History"), action: app.clearHistory)
                .disabled(app.history.items.isEmpty)
            Divider()
            Button(.lipici("Settings…"), action: app.openSettings)
                .keyboardShortcut(",")
            Button(.lipici("Quit Lipici")) { NSApp.terminate(nil) }
        }
        .speaksLanguage(of: app.preferences)
    }
}
