import SwiftUI

/// One of the two ways to open the list. It looks like a row of the list, and the chosen one is selected.
struct OpeningCard: View {
    let opening: ListOpening
    let title: LocalizedStringResource
    let explanation: LocalizedStringResource
    let color: RGB
    let preferences: Preferences

    @Environment(\.colorScheme) private var colorScheme

    private var isChosen: Bool { preferences.opening == opening }

    var body: some View {
        let colors = RowColors(app: color, isSelected: isChosen, isDark: colorScheme == .dark)

        Button(action: choose) {
            HStack(spacing: 12) {
                Capsule()
                    .fill(Color(colors.stripe))
                    .frame(width: 4)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color(colors.text))
                    Text(explanation)
                        .foregroundStyle(Color(colors.secondText))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(Color(isChosen ? colors.text : colors.stripe))
                    .accessibilityHidden(true)
            }
            .padding(12)
            .background(Color(colors.background), in: .rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color(colors.stripe), lineWidth: isChosen ? 1.5 : 0)
            }
            .contentShape(.rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private func choose() {
        preferences.opening = opening
    }
}
