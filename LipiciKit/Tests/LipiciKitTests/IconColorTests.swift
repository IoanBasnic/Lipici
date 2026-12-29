import AppKit
import Testing
@testable import LipiciKit

@Suite("Icon colour")
struct IconColorTests {
    @Test("COLOR-1: the strongest colour of the icon wins")
    func mainColor() throws {
        // A red shape on a large white tile, with a little blue.
        let icon = try draw { context in
            context.fill(.white, CGRect(x: 0, y: 0, width: 100, height: 100))
            context.fill(RGB(0.9, 0.2, 0.15), CGRect(x: 25, y: 25, width: 50, height: 50))
            context.fill(RGB(0.1, 0.3, 0.9), CGRect(x: 0, y: 0, width: 15, height: 15))
        }
        let color = try #require(IconColor.mainColor(of: icon))
        #expect(OKLab(color).distance(to: OKLab(RGB(0.9, 0.2, 0.15))) < 0.06, "\(color)")
    }

    @Test("COLOR-1: the space around an icon does not count")
    func transparentPixels() throws {
        let icon = try draw { $0.fill(RGB(0.1, 0.6, 0.3), CGRect(x: 40, y: 40, width: 20, height: 20)) }
        #expect(IconColor.mainColor(of: icon) != nil)
    }

    @Test("COLOR-2: black, white and grey icons have no main colour", arguments: [
        RGB.black, .white, RGB(0.5, 0.5, 0.5), RGB(0.2, 0.21, 0.22),
    ])
    func greyIcons(color: RGB) throws {
        let icon = try draw { $0.fill(color, CGRect(x: 10, y: 10, width: 80, height: 80)) }
        #expect(IconColor.mainColor(of: icon) == nil)
    }

    @Test("COLOR-2: a tiny coloured detail does not make a grey icon colourful")
    func smallDetail() throws {
        let icon = try draw { context in
            context.fill(RGB(0.15, 0.15, 0.15), CGRect(x: 0, y: 0, width: 100, height: 100))
            context.fill(RGB(1, 0, 0), CGRect(x: 48, y: 48, width: 10, height: 10))
        }
        #expect(IconColor.mainColor(of: icon) == nil)
    }

    @Test("COLOR-2: the same app always gets the same fixed colour")
    func fixedColor() {
        // Written down on purpose: the colour must not change between launches or versions.
        #expect(IconColor.fixedColor(for: "example.terminal") == IconColor.fixedColor(for: "example.terminal"))
        #expect(IconColor.fixedColorIndex(for: "example.terminal") == 1)
        #expect(IconColor.fixedColorIndex(for: "example.notes") == 2)

        let used = Set((1...200).map { IconColor.fixedColorIndex(for: "example.app\($0)") })
        #expect(used.count == IconColor.fixedColors.count, "every colour of the set is used")
    }

    @MainActor
    @Test("COLOR-5: the look of an app is calculated once")
    func calculatedOnce() {
        var count = 0
        let looks = AppLooks { _ in
            count += 1
            return NSImage(size: NSSize(width: 32, height: 32))
        }
        let app = SourceApp(id: "example.chat", name: "Chat", url: nil)
        for _ in 1...5 { _ = looks.look(for: app) }
        #expect(count == 1)
    }

    private func draw(_ drawing: (CGContext) -> Void) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil, width: 100, height: 100, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        drawing(context)
        return try #require(context.makeImage())
    }
}

private extension CGContext {
    func fill(_ color: RGB, _ rect: CGRect) {
        setFillColor(CGColor(srgbRed: color.red, green: color.green, blue: color.blue, alpha: 1))
        fill(rect)
    }
}
