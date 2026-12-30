import SwiftUI

/// Asks for the permission to read the clipboard.
struct ClipboardCard: View {
    let model: WelcomeModel

    var body: some View {
        PermissionCard(
            number: 2,
            color: RGB(0.11, 0.62, 0.62),
            title: .lipici("Remember what you copy"),
            purpose: .lipici("Lipici reads the text you copy, and keeps it in memory only."),
            isAllowed: model.clipboard == .allowed
        ) {
            if model.clipboard == .needsSettings {
                SettingHint(setting: .clipboard)
            }
            Button(
                model.clipboard == .needsSettings ? .lipici("Open System Settings") : .lipici("Allow…"), action: allow
            )
        }
    }

    private func allow() {
        Task { await model.allowClipboard() }
    }
}
