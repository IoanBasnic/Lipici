import SwiftUI

/// The menu of the menu bar icon (START-6).
struct MenuContent: View {
    let app: AppController

    var body: some View {
        if app.isSetupNeeded {
            Button("Finish Setup…", action: app.openSetup)
            Divider()
        }
        Button(app.isPaused ? "Resume" : "Pause") { app.isPaused.toggle() }
        Button("Clear History", action: app.clearHistory)
            .disabled(app.history.items.isEmpty)
        Divider()
        Button("Settings…", action: app.openSettings)
            .keyboardShortcut(",")
        Button("Quit Lipici") { NSApp.terminate(nil) }
    }
}
