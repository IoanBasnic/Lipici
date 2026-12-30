import AppKit

@MainActor
public final class LipiciAppDelegate: NSObject, NSApplicationDelegate {
    public let app = AppController()
    private lazy var settingsWindow: WindowOpener = WindowOpener { [app] in .settings(for: app.preferences) }
    private lazy var welcomeWindow: WindowOpener = WindowOpener { [weak self, app] in
        .welcome(for: app, preferences: app.preferences) {
            app.finishSetup()
            self?.welcomeWindow.close()
        }
    }

    public func applicationDidFinishLaunching(_ notification: Notification) {
        app.openSetup = { [weak self] in self?.welcomeWindow.open() }
        app.openSettings = { [weak self] in self?.settingsWindow.open() }
        app.start()
    }

    public func applicationWillTerminate(_ notification: Notification) {
        app.stop()
    }
}
