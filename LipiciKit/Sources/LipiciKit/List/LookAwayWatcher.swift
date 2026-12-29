import AppKit

/// Notices when you look elsewhere: a click outside the list, another app or another space (LIST-9).
@MainActor
final class LookAwayWatcher {
    private let notifications: NotificationCenter
    private let watchesClicks: Bool
    private var clickMonitors: [Any] = []
    private var observers: [any NSObjectProtocol] = []

    /// The tests use their own notifications and no clicks, so your work on the Mac does not disturb them.
    init(notifications: NotificationCenter = NSWorkspace.shared.notificationCenter, watchesClicks: Bool = true) {
        self.notifications = notifications
        self.watchesClicks = watchesClicks
    }

    /// Calls `onLookAway` when something happens outside of the window.
    func start(window: NSWindow, onLookAway: @escaping @MainActor () -> Void) {
        stop()
        if watchesClicks { watchClicks(outside: window, onLookAway: onLookAway) }

        observers = [
            NSWorkspace.didActivateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification,
        ].map { name in
            notifications.addObserver(forName: name, object: nil, queue: nil) { _ in
                // The workspace sends these on the main thread.
                MainActor.assumeIsolated { onLookAway() }
            }
        }
    }

    func stop() {
        clickMonitors.forEach(NSEvent.removeMonitor)
        clickMonitors = []
        observers.forEach(notifications.removeObserver)
        observers = []
    }

    /// macOS calls both monitors on the main thread.
    private func watchClicks(outside window: NSWindow, onLookAway: @escaping @MainActor () -> Void) {
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        let inOtherApps = NSEvent.addGlobalMonitorForEvents(matching: clicks) { _ in
            MainActor.assumeIsolated { onLookAway() }
        }
        // For example on the icon of Lipici in the menu bar.
        let inLipici = NSEvent.addLocalMonitorForEvents(matching: clicks) { [weak window] event in
            MainActor.assumeIsolated {
                if event.window !== window { onLookAway() }
            }
            return event
        }
        clickMonitors = [inOtherApps, inLipici].compactMap(\.self)
    }
}
