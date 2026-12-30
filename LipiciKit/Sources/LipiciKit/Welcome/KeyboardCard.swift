import SwiftUI

/// Asks for the permission to see ⌘V and to paste.
struct KeyboardCard: View {
    let model: WelcomeModel

    var body: some View {
        PermissionCard(
            number: 1,
            color: RGB(0.95, 0.42, 0.27),
            title: .lipici("Notice ⌘V and paste"),
            purpose: .lipici("""
                Lipici sees when you hold ⌘V, and sends ⌘V for the item you pick. It never records what you type.
                """),
            isAllowed: model.keyboard == .allowed
        ) {
            SettingHint(setting: .keyboard)
            HStack(spacing: 14) {
                Button(.lipici("Open System Settings"), action: model.allowKeyboard)
                Button(.lipici("Show Lipici in the Finder"), action: showInFinder)
                    .buttonStyle(.link)
                    .foregroundStyle(.link)
            }
        }
    }

    /// Helps when Lipici has to be added to the list by hand.
    private func showInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }
}
