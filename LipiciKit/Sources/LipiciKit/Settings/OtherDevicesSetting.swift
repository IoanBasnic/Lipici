import SwiftUI

/// Turns copies from an iPhone, an iPad or another Mac on and off (DEV-9).
struct OtherDevicesSetting: View {
    @Bindable var preferences: Preferences

    var body: some View {
        SettingRow(
            title: "Copies from your other devices",
            explanation: "Texts that you copy on your iPhone, your iPad or another Mac are in the list too."
        ) {
            Toggle("Copies from your other devices", isOn: $preferences.savesOtherDevices)
                .toggleStyle(.switch)
        }
    }
}
