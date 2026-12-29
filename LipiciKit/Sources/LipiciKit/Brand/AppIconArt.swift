import SwiftUI

/// The app icon, drawn in code. `scripts/make-icon.sh` turns it into the pictures that macOS needs.
public struct AppIconArt: View {
    /// The side of the coloured tile. It has no space around it.
    let side: Double

    private static let far = ridge((0, 0.62), (0.17, 1), (0.30, 0.68), (0.42, 0.88), (0.60, 0.5), (0.80, 0.97), (1, 0.6))
    private static let middle = ridge((0, 0.95), (0.20, 0.5), (0.36, 0.78), (0.55, 0.42), (0.74, 0.72), (0.86, 0.56), (1, 0.88))
    private static let near = ridge((0, 0.5), (0.13, 0.82), (0.34, 0.42), (0.52, 0.66), (0.70, 0.36), (0.90, 0.92), (1, 0.7))

    public init(side: Double) {
        self.side = side
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                stops: [
                    .init(color: Color(RGB(0.21, 0.18, 0.47)), location: 0),
                    .init(color: Color(RGB(0.52, 0.32, 0.69)), location: 0.34),
                    .init(color: Color(RGB(0.95, 0.48, 0.55)), location: 0.62),
                    .init(color: Color(RGB(1, 0.76, 0.49)), location: 0.82),
                ],
                startPoint: .top, endPoint: .bottom
            )
            MountainLayer(ridge: Self.far)
                .fill(Color(RGB(0.86, 0.47, 0.60)).opacity(0.8))
                .frame(height: side * 0.40)
            MountainLayer(ridge: Self.middle)
                .fill(Color(RGB(0.52, 0.29, 0.59)))
                .frame(height: side * 0.29)
            MountainLayer(ridge: Self.near)
                .fill(Color(RGB(0.22, 0.15, 0.40)))
                .frame(height: side * 0.18)
        }
        .overlay {
            GlueDropWithRows()
                .frame(width: side * 0.7 * GlueDrop.aspectRatio, height: side * 0.7)
                // One shadow for the drop, and none for the rows on it.
                .compositingGroup()
                .shadow(color: Color(RGB(0.13, 0.07, 0.30)).opacity(0.45), radius: side * 0.03, y: side * 0.018)
        }
        .frame(width: side, height: side)
    }

    private static func ridge(_ points: (Double, Double)...) -> [CGPoint] {
        points.map { CGPoint(x: $0.0, y: $0.1) }
    }
}
