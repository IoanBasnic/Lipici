import SwiftUI

/// One copy: stripe, number, icon, text, app and age.
struct RowView: View {
    let row: ListRow
    let isSelected: Bool

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let colors = RowColors(app: row.look.color, isSelected: isSelected, isDark: colorScheme == .dark)

        HStack(spacing: 0) {
            Capsule()
                .fill(Color(colors.stripe))
                .frame(width: 4)
                .padding(.vertical, 7)
                .padding(.leading, 6)
            Text(verbatim: row.number.map(String.init) ?? "")
                .font(.callout.monospacedDigit())
                .foregroundStyle(Color(colors.secondText))
                .frame(width: 24)
            RowIcon(icon: row.look.icon)
            VStack(alignment: .leading, spacing: 1) {
                RowText(kind: row.kind)
                    .font(.body)
                    .foregroundStyle(Color(colors.text))
                HStack(spacing: 6) {
                    Text(verbatim: "\(row.appName) · \(row.age)")
                        .font(.subheadline)
                        .foregroundStyle(Color(colors.secondText))
                    if row.isLatest {
                        // The chip is a little higher than its line. That must not move the text.
                        LatestChip(colors: colors).padding(.vertical, -2)
                    }
                }
            }
            .lineLimit(1)
            .padding(.leading, 9)
            .padding(.trailing, 10)
            Spacer(minLength: 0)
        }
        .frame(height: ListMetrics.rowHeight)
        .background(Color(colors.background), in: .rect(cornerRadius: ListMetrics.rowCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: ListMetrics.rowCornerRadius)
                .strokeBorder(Color(colors.stripe), lineWidth: isSelected ? 1.5 : 0)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.spokenText)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
