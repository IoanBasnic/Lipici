import SwiftUI

/// A row of mountains with straight slopes and slightly round tops, filled down to the bottom.
struct MountainLayer: Shape {
    /// The tops and valleys from left to right. Both numbers go from 0 to 1, and y counts from the bottom.
    let ridge: [CGPoint]

    func path(in rect: CGRect) -> Path {
        let points = ridge.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.maxY - $0.y * rect.height) }
        guard let first = points.first, let last = points.last else { return Path() }

        var path = Path()
        path.move(to: CGPoint(x: first.x, y: rect.maxY))
        path.addLine(to: first)
        for (corner, next) in zip(points.dropFirst(), points.dropFirst(2)) {
            path.addArc(tangent1End: corner, tangent2End: next, radius: rect.width * 0.035)
        }
        path.addLine(to: last)
        path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
