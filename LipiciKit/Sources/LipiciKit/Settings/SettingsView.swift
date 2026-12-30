import SwiftUI

/// Everything you can change. See specs/6-settings.md.
struct SettingsView: View {
    let preferences: Preferences

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(.lipici("Open the list"))
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            OpeningCard(
                opening: .hold,
                title: .lipici("When you hold ⌘V"),
                explanation: .lipici("A quick ⌘V pastes, as always."),
                color: RGB(0.95, 0.42, 0.27),
                preferences: preferences
            )
            OpeningCard(
                opening: .press,
                title: .lipici("When you press ⌘V"),
                explanation: .lipici("""
                    The list comes first. Press ⌘V again to paste the first row, or pick another one. \
                    Pictures and files are still pasted directly.
                    """),
                color: RGB(0.11, 0.62, 0.62),
                preferences: preferences
            )
            VStack(alignment: .leading, spacing: 18) {
                ListLengthSetting(preferences: preferences)
                OtherDevicesSetting(preferences: preferences)
                LanguageSetting(preferences: preferences)
            }
            .padding(.top, 14)
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 24)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
    }
}
