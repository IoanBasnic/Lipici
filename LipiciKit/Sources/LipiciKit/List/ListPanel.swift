import AppKit
import SwiftUI

/// A floating panel that never takes the focus from the current app (LIST-2).
final class ListPanel: NSPanel {
    init(rootView: some View) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        contentView = ClickableHostingView(rootView: rootView)

        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func show(at point: CGPoint) {
        if let size = contentView?.fittingSize { setContentSize(size) }
        setFrameTopLeftPoint(point)
        orderFrontRegardless()
    }
}

/// Accepts a click although the panel is not the key window. AppKit would ignore the first one.
private final class ClickableHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
