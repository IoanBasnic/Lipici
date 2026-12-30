import AppKit
@testable import LipiciKit
import SwiftUI

/// Draws a view on a transparent background.
@MainActor
func render(_ view: some View, scale: Double) -> CGImage {
    let renderer = ImageRenderer(content: view)
    renderer.scale = scale
    guard let image = renderer.cgImage else { fatalError("SwiftUI could not draw \(type(of: view)).") }
    return image
}

/// Draws a window with its frame. It never appears on the screen.
@MainActor
func render(_ window: NSWindow, isDark: Bool, scale: Double) -> CGImage {
    window.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
    window.layoutIfNeeded()
    // The welcome window asks for the permissions right after it appears.
    RunLoop.main.run(until: .now + 0.4)

    guard let frame = window.contentView?.superview, let picture = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(frame.bounds.width * scale), pixelsHigh: Int(frame.bounds.height * scale),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ) else { fatalError("The window has no frame.") }
    picture.size = frame.bounds.size
    frame.cacheDisplay(in: frame.bounds, to: picture)
    guard let image = picture.cgImage else { fatalError("The window could not be drawn.") }
    return image
}

/// Draws an AppKit image that draws itself, sharp at any size.
@MainActor
func render(_ image: NSImage, scale: Double) -> CGImage {
    guard let picture = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(image.size.width * scale), pixelsHigh: Int(image.size.height * scale),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ) else { fatalError("There is no room for the picture.") }
    picture.size = image.size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: picture)
    image.draw(in: CGRect(origin: .zero, size: image.size))
    NSGraphicsContext.restoreGraphicsState()
    guard let result = picture.cgImage else { fatalError("The image could not be drawn.") }
    return result
}

/// The open list of Lipici, as it is, without the scrolling around it.
struct OpenList: View {
    private let model = ListModel()
    private let isDark: Bool

    init(_ copies: [InventedCopy], selection: Int = 0, isDark: Bool = false, language: Language = .english) {
        self.isDark = isDark
        model.language = language
        let now = Date.now
        let rows = copies.enumerated().map { index, copy in
            let item = HistoryItem(copy: Copy(text: copy.text), app: copy.source, date: now - copy.minutes * 60)
            return ListRow(
                item: item, index: index, isLatest: index == 0, look: copy.look, language: language, now: now
            )
        }
        model.show(rows, pointer: .zero)
        model.moveSelection(by: selection)
    }

    var body: some View {
        RowStack(model: model) { _ in }
            .modifier(ListSurface())
            .environment(\.colorScheme, isDark ? .dark : .light)
            .environment(\.locale, model.language.locale)
    }
}

/// Settings that are never written to the disk of this Mac.
final class UnsavedDefaults: UserDefaults {
    override func object(forKey key: String) -> Any? { nil }
    override func string(forKey key: String) -> String? { nil }
    override func set(_ value: Any?, forKey key: String) {}
    override func set(_ value: Int, forKey key: String) {}
    override func set(_ value: Bool, forKey key: String) {}
}
