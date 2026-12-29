import SwiftUI

/// The drop with three coloured rows in it, like the rows of the list.
struct GlueDropWithRows: View {
    private static let rows: [(color: RGB, width: Double)] = [
        (RGB(1, 0.42, 0.27), 0.52), (RGB(1, 0.69, 0.13), 0.66), (RGB(0.11, 0.66, 0.63), 0.52),
    ]

    var body: some View {
        GlueDrop()
            .fill(LinearGradient(
                colors: [.white, Color(RGB(0.93, 0.90, 1))], startPoint: .top, endPoint: .bottom
            ))
            .overlay {
                GeometryReader { space in
                    VStack(spacing: space.size.height * 0.055) {
                        ForEach(Self.rows, id: \.color) { row in
                            Capsule()
                                .fill(Color(row.color))
                                .frame(width: space.size.width * row.width, height: space.size.height * 0.105)
                        }
                    }
                    .position(x: space.size.width / 2, y: space.size.height * 0.625)
                }
            }
    }
}
