#if DEBUG
import Foundation

/// Copies for the previews in Xcode. They use apps that come with macOS.
@MainActor
enum PreviewData {
    static func model(selection: Int = 0) -> ListModel {
        let model = ListModel()
        model.show(ListRow.rows(for: items, latest: items.first?.id, looks: AppLooks(), language: .best()), pointer: .zero)
        model.moveSelection(by: selection)
        return model
    }

    static func welcomeModel(keyboard: Bool, clipboard: ClipboardAccess) -> WelcomeModel {
        WelcomeModel(system: WelcomeModel.System(
            startKeyboard: { keyboard },
            requestKeyboard: {},
            clipboardAccess: { clipboard },
            readClipboard: {},
            open: { _ in },
            setOpensAtLogin: { _ in }
        )) {}
    }

    private static let items = [
        item("Meeting moved to 3 pm, can you tell Ana?", "Messages", minutes: 0),
        item("https://bakery.example/menu?day=friday", "Music", minutes: 2),
        item("#FF6B35", "Freeform", minutes: 5),
        item("Water the plants, then call the bakery about the cake", "Notes", minutes: 12),
        item("Lunch with Ana at the lake", "Mail", minutes: 26),
        item("let answer = history.items.first", "Utilities/Terminal", minutes: 41),
    ]

    private static func item(_ text: String, _ app: String, minutes: Double) -> HistoryItem {
        let url = URL(filePath: "/System/Applications/\(app).app")
        let source = SourceApp(bundleIdentifier: "preview.\(app)", url: url, name: app)
        return HistoryItem(copy: Copy(text: text), app: source, date: .now - minutes * 60)
    }
}
#endif
