import AppKit
import SwiftUI

/// A floating panel that never takes the focus from the current app (LIST-2).
final class ListPanel: NSPanel {
    init(rootView: some View) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        let hostingView = ClickableHostingView(rootView: rootView)
        // The panel decides about its size, so SwiftUI does not have to measure all rows.
        hostingView.sizingOptions = []
        contentView = hostingView

        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        acceptsMouseMovedEvents = true
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    /// Shows the panel. It is drawn first, so it never appears empty.
    func show(in frame: CGRect) {
        setFrame(frame, display: true)
        invalidateShadow()
        orderFrontRegardless()
    }
}

/// Accepts a click although the panel is not the key window. AppKit would ignore the first one.
private final class ClickableHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
