import SwiftUI

/// The icon of the source app. Its name stands next to it, so VoiceOver can skip it.
struct RowIcon: View {
    let icon: CGImage?

    var body: some View {
        Group {
            if let icon {
                Image(decorative: icon, scale: 2)
                    .resizable()
                    .interpolation(.high)
            } else {
                Image(systemName: "app")
                    .resizable()
                    .accessibilityHidden(true)
            }
        }
        .frame(width: ListMetrics.iconSize, height: ListMetrics.iconSize)
    }
}
