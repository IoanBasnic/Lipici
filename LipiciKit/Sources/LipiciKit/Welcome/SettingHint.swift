import SwiftUI

/// Says where to go in System Settings and what to do there.
struct SettingHint: View {
    let setting: SystemSetting

    var body: some View {
        Text("In \(Text(verbatim: setting.name()).bold()): \(Text(setting.instruction()))", bundle: #bundle)
            .fixedSize(horizontal: false, vertical: true)
    }
}
