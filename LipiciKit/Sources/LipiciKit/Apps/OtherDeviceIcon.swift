import AppKit

/// The icon for copies from another device: a phone that sends something (DEV-2).
enum OtherDeviceIcon {
    static let image = NSImage(size: NSSize(width: 64, height: 64), flipped: true) { _ in
        guard let context = NSGraphicsContext.current?.cgContext, let gradient = CGGradient(
            colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
            colors: [CGColor(srgbRed: 0.45, green: 0.52, blue: 0.98, alpha: 1), CGColor(srgbRed: 0.31, green: 0.30, blue: 0.83, alpha: 1)] as CFArray,
            locations: nil
        ) else { return false }

        // The same shape and size as the icons of apps.
        context.addPath(rounded(CGRect(x: 6, y: 6, width: 52, height: 52), radius: 12))
        context.clip()
        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 6), end: CGPoint(x: 0, y: 58), options: [])

        context.setStrokeColor(.white)
        context.setFillColor(.white)
        context.setLineWidth(3.4)
        context.setLineCap(.round)
        context.addPath(rounded(CGRect(x: 16.5, y: 15.5, width: 18, height: 33), radius: 4.5))
        context.strokePath()
        context.addPath(rounded(CGRect(x: 22.5, y: 42, width: 6, height: 2.4), radius: 1.2))
        context.fillPath()
        // Two waves to the right.
        for radius in [8.0, 14.5] {
            context.addArc(
                center: CGPoint(x: 33, y: 32), radius: radius, startAngle: -0.72, endAngle: 0.72, clockwise: false
            )
            context.strokePath()
        }
        return true
    }

    private static func rounded(_ rect: CGRect, radius: Double) -> CGPath {
        CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    }
}
