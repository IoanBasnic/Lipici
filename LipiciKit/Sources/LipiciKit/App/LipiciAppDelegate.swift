import AppKit

@MainActor
public final class LipiciAppDelegate: NSObject, NSApplicationDelegate {
    public let app = AppController()
    private lazy var welcomeWindow = WelcomeWindow(app: app)

    public func applicationDidFinishLaunching(_ notification: Notification) {
        app.openSetup = { [weak self] in self?.welcomeWindow.show() }
        app.start()
    }

    public func applicationWillTerminate(_ notification: Notification) {
        app.stop()
    }
}
