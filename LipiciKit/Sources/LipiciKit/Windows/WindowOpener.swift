import AppKit

/// Opens one window, brings it to the front, and forgets it when it closes.
@MainActor
final class WindowOpener: NSObject, NSWindowDelegate {
    private let makeWindow: () -> NSWindow
    private var window: NSWindow?

    init(_ makeWindow: @escaping () -> NSWindow) {
        self.makeWindow = makeWindow
    }

    func open() {
        let isNew = window == nil
        let window = window ?? makeWindow()
        window.delegate = self
        self.window = window
        if isNew { window.center() }

        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        // Lipici has no icon in the Dock, so a hidden window would be hard to find.
        window.orderFrontRegardless()
    }

    func close() {
        window?.close()
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
    }
}
