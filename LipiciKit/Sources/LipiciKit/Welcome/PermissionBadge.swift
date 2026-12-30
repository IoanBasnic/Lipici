import SwiftUI

/// The number of a step, or a check mark when it is done.
struct PermissionBadge: View {
    let number: Int
    let isAllowed: Bool
    let color: RGB

    var body: some View {
        if isAllowed {
            Label(.lipici("Allowed"), systemImage: "checkmark.circle.fill")
                .font(.callout.bold())
        } else {
            Text(number, format: .number)
                .font(.callout.bold().monospacedDigit())
                .frame(width: 20, height: 20)
                .overlay { Circle().strokeBorder(Color(color), lineWidth: 1.5) }
                .accessibilityLabel(Text(.lipici("Step \(number), not allowed yet")))
        }
    }
}
