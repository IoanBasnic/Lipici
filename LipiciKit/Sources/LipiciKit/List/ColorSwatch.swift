import SwiftUI

/// A small square in the colour that a colour code stands for (LIST-12).
struct ColorSwatch: View {
    let color: RGB
    let opacity: Double

    var body: some View {
        RoundedRectangle(cornerRadius: 3.5)
            .fill(Color(color).opacity(opacity))
            .strokeBorder(.primary.opacity(0.35), lineWidth: 0.5)
            // Shows through when the code has an opacity.
            .background(.white, in: .rect(cornerRadius: 3.5))
            .frame(width: 13, height: 13)
    }
}
