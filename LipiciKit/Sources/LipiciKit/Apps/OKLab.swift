import Foundation

/// A colour in the OKLab colour space, where equal steps look equally large.
/// The numbers come from Björn Ottosson, who published OKLab for everybody to use.
struct OKLab: Equatable, Sendable {
    var lightness: Double
    /// From green to red.
    var a: Double
    /// From blue to yellow.
    var b: Double

    init(lightness: Double, a: Double, b: Double) {
        self.lightness = lightness
        self.a = a
        self.b = b
    }

    init(_ rgb: RGB) {
        let (red, green, blue) = (RGB.linear(rgb.red), RGB.linear(rgb.green), RGB.linear(rgb.blue))
        let l = cbrt(0.4122214708 * red + 0.5363325363 * green + 0.0514459929 * blue)
        let m = cbrt(0.2119034982 * red + 0.6806995451 * green + 0.1073969566 * blue)
        let s = cbrt(0.0883024619 * red + 0.2817188376 * green + 0.6299787005 * blue)
        lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
        a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
        b = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    }

    /// The nearest colour that a screen can show.
    var rgb: RGB {
        let l = pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3)
        let m = pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3)
        let s = pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3)
        func channel(_ value: Double) -> Double { min(max(RGB.gamma(value), 0), 1) }
        return RGB(
            channel(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
            channel(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
            channel(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
        )
    }

    /// How colourful it is. Greys have 0, and very bright colours about 0.3.
    var chroma: Double { hypot(a, b) }

    /// The place on the colour wheel, from 0 to 1.
    var hue: Double {
        let turns = atan2(b, a) / (2 * .pi)
        return turns < 0 ? turns + 1 : turns
    }

    func distance(to other: OKLab) -> Double {
        hypot(lightness - other.lightness, hypot(a - other.a, b - other.b))
    }
}
