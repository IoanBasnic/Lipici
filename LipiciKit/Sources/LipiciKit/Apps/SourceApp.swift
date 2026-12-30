import AppKit

/// The app that a copy came from.
struct SourceApp: Hashable, Identifiable, Sendable {
    /// The bundle identifier, or the name for apps that have none.
    let id: String
    let name: String
    /// Where the app is installed. Its icon comes from there.
    let url: URL?

    static let unknown = SourceApp(id: "unknown", name: "Unknown app", url: nil)
    /// An iPhone, an iPad or another Mac. macOS does not tell which one (DEV-2).
    static let otherDevice = SourceApp(id: "other device", name: "Another device", url: nil)

    /// The name in the list. Apps have only one, and the two special cases are words of Lipici.
    func name(in language: Language) -> String {
        switch self {
        case .unknown: language.text(.lipici("Unknown app"))
        case .otherDevice: language.text(.lipici("Another device"))
        default: name
        }
    }
}

extension SourceApp {
    init(_ app: NSRunningApplication) {
        self.init(bundleIdentifier: app.bundleIdentifier, url: app.bundleURL, name: app.localizedName)
    }

    /// Takes the name that the Finder shows. Some apps call themselves something shorter,
    /// for example "Code" for "Visual Studio Code".
    init(bundleIdentifier: String?, url: URL?, name: String?) {
        let finderName = try? url?.resourceValues(forKeys: [.localizedNameKey]).localizedName
        guard let shownName = (finderName ?? name)?.replacing(/\.app$/, with: "") ?? bundleIdentifier else {
            self = .unknown
            return
        }
        self.init(id: bundleIdentifier ?? shownName, name: shownName, url: url)
    }

    @MainActor
    static var frontmost: SourceApp? {
        NSWorkspace.shared.frontmostApplication.map(SourceApp.init)
    }
}
