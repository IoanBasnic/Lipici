#if DEBUG
import SwiftUI

#Preview("List, light") {
    ListView(model: PreviewData.model()) { _ in }
        .frame(width: ListMetrics.width, height: ListMetrics.height(rowCount: 6))
        .padding(30)
        .preferredColorScheme(.light)
}

#Preview("List, dark, third row") {
    ListView(model: PreviewData.model(selection: 2)) { _ in }
        .frame(width: ListMetrics.width, height: ListMetrics.height(rowCount: 6))
        .padding(30)
        .preferredColorScheme(.dark)
}

#Preview("Welcome, first launch") {
    WelcomeView(model: PreviewData.welcomeModel(keyboard: false, clipboard: .undecided))
}

#Preview("Welcome, one step left") {
    WelcomeView(model: PreviewData.welcomeModel(keyboard: true, clipboard: .asksEveryTime))
}

#Preview("Settings") {
    SettingsView(preferences: Preferences())
}

#Preview("App icon") {
    AppIconArt(side: 256)
        .clipShape(.rect(cornerRadius: 58))
        .padding(30)
}
#endif
