import AppKit
import UniformTypeIdentifiers

/// Loads the icon of an app and finds its colour, once per app (COLOR-5).
@MainActor
final class AppLooks {
    /// Twice the size in the list, for sharp icons on a Retina screen.
    private static let iconPixels = Int(ListMetrics.iconSize * 2)

    private let loadIcon: @MainActor (SourceApp) -> NSImage
    private var looks: [SourceApp.ID: AppLook] = [:]

    init(loadIcon: @escaping @MainActor (SourceApp) -> NSImage = AppLooks.systemIcon) {
        self.loadIcon = loadIcon
    }

    func look(for app: SourceApp) -> AppLook {
        if let look = looks[app.id] { return look }
        let icon = Self.render(loadIcon(app))
        let color = icon.flatMap(IconColor.mainColor) ?? IconColor.fixedColor(for: app.id)
        let look = AppLook(icon: icon, color: color)
        looks[app.id] = look
        return look
    }

    static func systemIcon(for app: SourceApp) -> NSImage {
        if app == .otherDevice {
            OtherDeviceIcon.image
        } else if let url = app.url {
            NSWorkspace.shared.icon(forFile: url.path(percentEncoded: false))
        } else {
            NSWorkspace.shared.icon(for: .applicationBundle)
        }
    }

    /// Draws the icon once in the size of the list. The original can be many times larger.
    private static func render(_ image: NSImage) -> CGImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB), let context = CGContext(
            data: nil, width: iconPixels, height: iconPixels, bitsPerComponent: 8, bytesPerRow: 0,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.interpolationQuality = .high

        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        image.draw(in: CGRect(x: 0, y: 0, width: iconPixels, height: iconPixels))
        return context.makeImage()
    }
}
