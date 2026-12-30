import SwiftUI

/// One permission. It looks like a row of the list, and gets a check mark when it is given.
struct PermissionCard<Actions: View>: View {
    let number: Int
    let color: RGB
    let title: LocalizedStringResource
    let purpose: LocalizedStringResource
    let isAllowed: Bool
    @ViewBuilder let actions: Actions

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let colors = RowColors(app: color, isSelected: false, isDark: colorScheme == .dark)

        HStack(alignment: .top, spacing: 12) {
            Capsule()
                .fill(Color(colors.stripe))
                .frame(width: 4)
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(title).font(.headline)
                        Spacer()
                        PermissionBadge(number: number, isAllowed: isAllowed, color: colors.stripe)
                    }
                    Text(purpose)
                        .foregroundStyle(Color(colors.secondText))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !isAllowed { actions }
            }
            .foregroundStyle(Color(colors.text))
        }
        .padding(12)
        .background(Color(colors.background), in: .rect(cornerRadius: 14))
    }
}
