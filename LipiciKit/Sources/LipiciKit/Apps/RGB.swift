import SwiftUI

/// A colour in the sRGB colour space. Every part goes from 0 to 1.
struct RGB: Hashable, Sendable {
    let red: Double
    let green: Double
    let blue: Double

    static let black = RGB(0, 0, 0)
    static let white = RGB(1, 1, 1)

    init(_ red: Double, _ green: Double, _ blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    /// The contrast ratio of the Web Content Accessibility Guidelines, from 1 to 21.
    func contrast(with other: RGB) -> Double {
        let (lighter, darker) = (max(luminance, other.luminance), min(luminance, other.luminance))
        return (lighter + 0.05) / (darker + 0.05)
    }

    /// Lays this colour over another one with the given opacity.
    func over(_ background: RGB, opacity: Double) -> RGB {
        func mix(_ top: Double, _ bottom: Double) -> Double { top * opacity + bottom * (1 - opacity) }
        return RGB(mix(red, background.red), mix(green, background.green), mix(blue, background.blue))
    }

    private var luminance: Double {
        0.2126 * Self.linear(red) + 0.7152 * Self.linear(green) + 0.0722 * Self.linear(blue)
    }

    /// Removes the gamma curve of sRGB, so that adding light works like in the real world.
    static func linear(_ value: Double) -> Double {
        value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    static func gamma(_ value: Double) -> Double {
        value <= 0.0031308 ? value * 12.92 : 1.055 * pow(value, 1 / 2.4) - 0.055
    }
}

extension Color {
    init(_ rgb: RGB) {
        self.init(.sRGB, red: rgb.red, green: rgb.green, blue: rgb.blue)
    }
}
