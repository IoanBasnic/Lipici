import LipiciKit
import SwiftUI

@main
struct LipiciApp: App {
    @NSApplicationDelegateAdaptor private var delegate: LipiciAppDelegate

    var body: some Scene {
        LipiciMenuBar(app: delegate.app)
    }
}
