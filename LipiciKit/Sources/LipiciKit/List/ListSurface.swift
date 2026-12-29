import SwiftUI

/// The round, opaque sheet under the rows. It is opaque so that the text always has the same contrast.
struct ListSurface: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .background(Color(RowColors.canvas(isDark: colorScheme == .dark)))
            .clipShape(.rect(cornerRadius: ListMetrics.cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: ListMetrics.cornerRadius)
                    .strokeBorder(.primary.opacity(contrast == .increased ? 0.6 : 0.14), lineWidth: 1)
            }
    }
}
