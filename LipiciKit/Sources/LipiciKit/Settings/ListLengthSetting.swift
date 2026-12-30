import SwiftUI

/// Changes how many copies the list has (SET-7).
struct ListLengthSetting: View {
    @Bindable var preferences: Preferences

    var body: some View {
        SettingRow(
            title: "Copies in the list",
            explanation: "From 5 to 50. When a new copy comes, the oldest one leaves."
        ) {
            TextField("Copies in the list", value: $preferences.listLength, format: .number)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: 44)
            Stepper("Copies in the list", value: $preferences.listLength, in: Preferences.lengths)
        }
    }
}
