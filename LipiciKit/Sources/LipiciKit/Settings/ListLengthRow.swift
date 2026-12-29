import SwiftUI

/// Changes how many copies the list has (SET-7).
struct ListLengthRow: View {
    @Bindable var preferences: Preferences

    var body: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Copies in the list")
                    .font(.headline)
                Text("From 5 to 50. When a new copy comes, the oldest one leaves.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityHidden(true)
            Spacer(minLength: 12)
            TextField("Copies in the list", value: $preferences.listLength, format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: 44)
            Stepper("Copies in the list", value: $preferences.listLength, in: Preferences.lengths)
                .labelsHidden()
        }
    }
}
