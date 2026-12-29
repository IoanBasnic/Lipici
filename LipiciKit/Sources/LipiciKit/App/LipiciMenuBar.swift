import SwiftUI

/// The icon in the menu bar. It is the only thing you see while the list is closed.
public struct LipiciMenuBar: Scene {
    private let app: AppController

    public init(app: AppController) {
        self.app = app
    }

    public var body: some Scene {
        MenuBarExtra("Lipici", systemImage: "drop.fill") {
            Button("Quit Lipici") { NSApp.terminate(nil) }
        }
    }
}
