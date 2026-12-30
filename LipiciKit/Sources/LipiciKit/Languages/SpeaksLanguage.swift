import SwiftUI

/// Shows a view in the language that Lipici speaks. It changes as soon as somebody chooses another one (LANG-5).
private struct SpeaksLanguage: ViewModifier {
    let preferences: Preferences

    func body(content: Content) -> some View {
        content.environment(\.locale, preferences.language.locale)
    }
}

extension View {
    func speaksLanguage(of preferences: Preferences) -> some View {
        modifier(SpeaksLanguage(preferences: preferences))
    }
}
