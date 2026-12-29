import AppKit

/// A window of Lipici. It keeps its size, and closes with ⌘W and Esc.
///
/// An app without an icon in the Dock has no File menu that could do this.
final class SmallWindow: NSWindow {
    init(title: String, content: NSViewController) {
        super.init(
            contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: true
        )
        contentViewController = content
        // The size has to be known before the window is placed in the middle of the screen.
        setContentSize(content.view.fittingSize)
        self.title = title
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
    }

    /// Esc comes this way while a text field has the focus.
    override func cancelOperation(_ sender: Any?) {
        close()
    }

    /// And this way when nothing has the focus.
    override func keyDown(with event: NSEvent) {
        if event.keyCode == KeyCode.escape { close() } else { super.keyDown(with: event) }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .shift, .option, .control])
        if modifiers == .command, event.charactersIgnoringModifiers == "w" {
            close()
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}
