import SwiftUI

/// Changes how many copies the list has (SET-7).
struct ListLengthSetting: View {
    @Bindable var preferences: Preferences

    var body: some View {
        SettingRow(
            title: .lipici("Copies in the list"),
            explanation: .lipici("From 5 to 50. When a new copy comes, the oldest one leaves.")
        ) {
            TextField(.lipici("Copies in the list"), value: $preferences.listLength, format: .number)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: 44)
            Stepper(.lipici("Copies in the list"), value: $preferences.listLength, in: Preferences.lengths)
        }
    }
}
