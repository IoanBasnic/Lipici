import SwiftUI

/// Chooses the language of Lipici (LANG-5).
struct LanguageSetting: View {
    @Bindable var preferences: Preferences

    var body: some View {
        SettingRow(title: .lipici("Language"), explanation: .lipici("For the menu, windows and list.")) {
            Picker(.lipici("Language"), selection: $preferences.chosenLanguage) {
                Text(.lipici("Same as the Mac")).tag(Language?.none)
                Divider()
                ForEach(Language.allCases) { language in
                    Text(verbatim: language.name).tag(Language?.some(language))
                }
            }
            .fixedSize()
        }
    }
}
