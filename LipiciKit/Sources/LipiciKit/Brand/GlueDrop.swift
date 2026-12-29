import SwiftUI

/// A drop of glue, the mark of Lipici. It looks best when it is a little higher than wide.
struct GlueDrop: Shape {
    /// The width that fits a height of 1.
    static let aspectRatio = 0.8

    func path(in rect: CGRect) -> Path {
        func point(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        path.move(to: point(0.45, 0.035))
        path.addQuadCurve(to: point(0.55, 0.035), control: point(0.5, -0.025))
        path.addCurve(to: point(1, 0.6), control1: point(0.68, 0.2), control2: point(1, 0.39))
        path.addCurve(to: point(0.5, 1), control1: point(1, 0.821), control2: point(0.776, 1))
        path.addCurve(to: point(0, 0.6), control1: point(0.224, 1), control2: point(0, 0.821))
        path.addCurve(to: point(0.45, 0.035), control1: point(0, 0.39), control2: point(0.32, 0.2))
        path.closeSubpath()
        return path
    }
}
