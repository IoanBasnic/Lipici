import CoreGraphics

/// Finds the colour that stands for an app.
enum IconColor {
    /// Colours for apps with a black, white or grey icon (COLOR-2).
    static let fixedColors = [
        RGB(0.85, 0.38, 0.23), RGB(0.85, 0.60, 0.11), RGB(0.49, 0.60, 0.18), RGB(0.18, 0.62, 0.42),
        RGB(0.12, 0.60, 0.66), RGB(0.25, 0.47, 0.85), RGB(0.49, 0.36, 0.84), RGB(0.80, 0.29, 0.50),
    ]

    static func fixedColor(for id: SourceApp.ID) -> RGB {
        fixedColors[fixedColorIndex(for: id)]
    }

    /// Swift's own hash changes with every launch, so this uses the FNV-1a hash.
    static func fixedColorIndex(for id: SourceApp.ID) -> Int {
        let hash = id.utf8.reduce(0xcbf2_9ce4_8422_2325 as UInt64) { ($0 ^ UInt64($1)) &* 0x100_0000_01b3 }
        return Int(hash % UInt64(fixedColors.count))
    }

    /// Returns the strongest colour of an icon, or nil when it is black, white or grey (COLOR-1).
    ///
    /// The pixels are sorted by hue into groups. The most colourful group wins.
    static func mainColor(of icon: CGImage) -> RGB? {
        var groups = [Group](repeating: Group(), count: 24)
        var visible = 0
        var colorful = 0

        for color in pixels(of: icon) {
            visible += 1
            let lab = OKLab(color)
            guard lab.chroma > 0.06 else { continue }
            colorful += 1
            groups[Int(lab.hue * Double(groups.count)) % groups.count].add(lab)
        }
        guard visible > 0, Double(colorful) / Double(visible) > 0.06 else { return nil }

        // A colour can lie on the border between two groups, so the neighbours count too.
        let candidates = groups.indices.map { index in
            groups[index] + groups[(index + 1) % groups.count] + groups[(index + groups.count - 1) % groups.count]
        }
        return candidates.max { $0.weight < $1.weight }?.average.rgb
    }

    /// The visible pixels of an icon at a small size.
    private static func pixels(of icon: CGImage) -> [RGB] {
        let side = 32
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        let isDrawn = bytes.withUnsafeMutableBytes { buffer in
            guard let space = CGColorSpace(name: CGColorSpace.sRGB), let context = CGContext(
                data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .high
            context.draw(icon, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return [] }

        return stride(from: 0, to: bytes.count, by: 4).compactMap { offset in
            let opacity = Double(bytes[offset + 3])
            guard opacity > 127 else { return nil }
            func channel(_ index: Int) -> Double { min(Double(bytes[offset + index]) / opacity, 1) }
            return RGB(channel(0), channel(1), channel(2))
        }
    }

    /// Pixels with a similar hue. Colourful pixels weigh more than pale ones.
    private struct Group {
        var weight = 0.0
        private var sum = OKLab(lightness: 0, a: 0, b: 0)

        mutating func add(_ lab: OKLab) {
            let chroma = lab.chroma
            weight += chroma
            sum.lightness += lab.lightness * chroma
            sum.a += lab.a * chroma
            sum.b += lab.b * chroma
        }

        var average: OKLab {
            OKLab(lightness: sum.lightness / weight, a: sum.a / weight, b: sum.b / weight)
        }

        static func + (left: Group, right: Group) -> Group {
            var group = left
            group.weight += right.weight
            group.sum.lightness += right.sum.lightness
            group.sum.a += right.sum.a
            group.sum.b += right.sum.b
            return group
        }
    }
}
