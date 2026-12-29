import CoreGraphics
import Testing
@testable import LipiciKit

/// macOS counts from the bottom left, so "below" means a smaller y.
@Suite("Panel placement")
struct PanelPlacementTests {
    private let screen = CGRect(x: 0, y: 80, width: 1440, height: 820)
    private let size = CGSize(width: 360, height: 460)

    @Test("LIST-1: the list opens to the lower right of the pointer")
    func besidePointer() {
        let frame = PanelPlacement.frame(size: size, pointer: CGPoint(x: 400, y: 700), screen: screen)
        #expect(frame.minX == 408)
        #expect(frame.maxY == 692)
        #expect(frame.size == size)
    }

    @Test("LIST-1: the list is completely visible wherever the pointer is")
    func everywhere() {
        for x in stride(from: 0.0, through: 1440, by: 60) {
            for y in stride(from: 0.0, through: 900, by: 60) {
                let frame = PanelPlacement.frame(size: size, pointer: CGPoint(x: x, y: y), screen: screen)
                #expect(screen.contains(frame), "pointer at \(x), \(y)")
            }
        }
    }

    @Test("LIST-1: it works on a second screen to the left")
    func secondScreen() {
        let left = CGRect(x: -1920, y: -200, width: 1920, height: 1080)
        let frame = PanelPlacement.frame(size: size, pointer: CGPoint(x: -5, y: -190), screen: left)
        #expect(left.contains(frame))
    }

    @Test("LIST-1: on a very small screen the list gets shorter")
    func smallScreen() {
        let small = CGRect(x: 0, y: 0, width: 800, height: 300)
        let frame = PanelPlacement.frame(size: size, pointer: CGPoint(x: 10, y: 290), screen: small)
        #expect(small.contains(frame))
        #expect(frame.height < size.height)
    }
}
