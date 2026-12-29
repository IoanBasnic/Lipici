import CoreGraphics

/// Finds the place for the list (LIST-1). macOS counts from the bottom left of the screen.
enum PanelPlacement {
    /// The distance to the pointer, and to the edges of the screen.
    private static let gap = 8.0

    static func frame(size: CGSize, pointer: CGPoint, screen: CGRect) -> CGRect {
        let area = screen.insetBy(dx: gap, dy: gap)
        let width = min(size.width, area.width)
        let height = min(size.height, area.height)
        let left = min(max(pointer.x + gap, area.minX), area.maxX - width)
        let top = max(min(pointer.y - gap, area.maxY), area.minY + height)
        return CGRect(x: left, y: top - height, width: width, height: height)
    }
}
