import AppKit
import Observation

/// A window of Lipici. It keeps its size, and closes with ⌘W and Esc.
///
/// An app without an icon in the Dock has no File menu that could do this.
final class SmallWindow: NSWindow {
    private let makeTitle: @MainActor () -> String

    /// The title is made again when something changes that it depends on, such as the language.
    init(title makeTitle: @escaping @MainActor () -> String, content: NSViewController) {
        self.makeTitle = makeTitle
        super.init(
            contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: true
        )
        contentViewController = content
        // The size has to be known before the window is placed in the middle of the screen.
        setContentSize(content.view.fittingSize)
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
        updateTitle()
    }

    private func updateTitle() {
        withObservationTracking {
            title = makeTitle()
        } onChange: { [weak self] in
            // This is called right before the change.
            Task { @MainActor in self?.updateTitle() }
        }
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
