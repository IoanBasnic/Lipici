import AppKit
import SwiftUI

/// The drop for the menu bar, in one colour. macOS picks black or white (START-7).
enum MenuBarGlyph {
    static func image(isPaused: Bool, language: Language) -> NSImage {
        let size = NSSize(width: 14, height: 17)
        let image = NSImage(size: size, flipped: true) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            let drop = rect.insetBy(dx: 0.9, dy: 0.9)

            if isPaused {
                // Only the outline, with the two bars of a pause sign.
                context.addPath(GlueDrop().path(in: drop.insetBy(dx: 0.3, dy: 0.3)).cgPath)
                context.setLineWidth(1.3)
                context.strokePath()
                for x in [5.0, 7.6] {
                    context.addPath(CGPath(roundedRect: CGRect(x: x, y: 8, width: 1.4, height: 5), cornerWidth: 0.7, cornerHeight: 0.7, transform: nil))
                }
                context.fillPath()
            } else {
                context.addPath(GlueDrop().path(in: drop).cgPath)
                context.fillPath()
                // The rows are cut out of the drop.
                context.setBlendMode(.clear)
                for (y, width) in [(7.4, 5.6), (10, 7.2), (12.6, 5.6)] {
                    context.addPath(CGPath(roundedRect: CGRect(x: (size.width - width) / 2, y: y, width: width, height: 1.2), cornerWidth: 0.6, cornerHeight: 0.6, transform: nil))
                }
                context.fillPath()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = isPaused ? language.text(.lipici("Lipici, paused")) : "Lipici"
        return image
    }
}
