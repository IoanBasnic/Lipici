import SwiftUI

/// The only window of Lipici. It explains the two permissions and disappears for good.
struct WelcomeView: View {
    @Bindable var model: WelcomeModel

    var body: some View {
        VStack(spacing: 0) {
            AppIconArt(side: 76)
                .clipShape(.rect(cornerRadius: 17))
                .accessibilityHidden(true)
            Text(.lipici("Welcome to Lipici"))
                .font(.largeTitle.bold())
                .padding(.top, 14)
            Text(.lipici("Hold ⌘V, and your last 20 copies appear.\nFor that, macOS needs your OK twice."))
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            VStack(spacing: 10) {
                KeyboardCard(model: model)
                ClipboardCard(model: model)
            }
            .padding(.top, 22)

            HStack {
                Toggle(.lipici("Open Lipici when you log in"), isOn: $model.opensAtLogin)
                Spacer()
                Button(.lipici("Start"), action: model.start)
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
                    .disabled(!model.canStart)
            }
            .padding(.top, 20)
        }
        .padding(.horizontal, 28)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)
        .task { await keepChecking() }
    }

    /// Permissions change in another app, so the window looks again every second (START-4).
    private func keepChecking() async {
        while !Task.isCancelled {
            await model.refresh()
            try? await Task.sleep(for: .seconds(1))
        }
    }
}
