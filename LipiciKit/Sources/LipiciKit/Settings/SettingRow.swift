import SwiftUI

/// One setting: what it does on the left, and its control on the right.
struct SettingRow<Control: View>: View {
    let title: LocalizedStringResource
    let explanation: LocalizedStringResource
    @ViewBuilder let control: Control

    var body: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    // The control has the same name, and VoiceOver should not say it twice.
                    .accessibilityHidden(true)
                Text(explanation)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            control
                .labelsHidden()
        }
    }
}
