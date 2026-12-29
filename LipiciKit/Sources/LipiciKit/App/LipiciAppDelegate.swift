import AppKit

@MainActor
public final class LipiciAppDelegate: NSObject, NSApplicationDelegate {
    public let app = AppController()

    public func applicationDidFinishLaunching(_ notification: Notification) {
        app.start()
    }
}
