import SwiftUI

/// Marks the newest copy (LIST-17).
struct LatestChip: View {
    let colors: RowColors

    var body: some View {
        Text(.lipici("Latest"))
            .font(.caption.bold())
            .foregroundStyle(Color(colors.chipText))
            .padding(.horizontal, 6)
            .padding(.vertical, 1)
            .background(Color(colors.stripe), in: .capsule)
            .fixedSize()
    }
}
