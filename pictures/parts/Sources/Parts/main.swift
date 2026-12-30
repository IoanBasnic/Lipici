import AppKit
@testable import LipiciKit
import SwiftUI

// Renders all parts of the interface that the scenes need. Usage: Parts <folder>

guard CommandLine.arguments.count == 2 else {
    print("Usage: Parts <folder>")
    exit(1)
}
let folder = URL(filePath: CommandLine.arguments[1])
NSApplication.shared.setActivationPolicy(.accessory)

@MainActor
func save(_ image: CGImage, as name: String) throws {
    guard let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    try png.write(to: folder.appending(path: "\(name).png"))
}

let lists: [(name: String, list: OpenList)] = [
    ("list-morning", OpenList(.morning)),
    ("list-sources", OpenList(.sources)),
    ("list-phone", OpenList(.phone)),
    ("list-romanian", OpenList(.romanian, language: .romanian)),
    ("list-german", OpenList(.german, language: .german)),
    ("list-french", OpenList(.french, language: .french)),
    ("list-keys", OpenList(.shopping, selection: 1)),
    ("list-links", OpenList(.links)),
    ("list-colors", OpenList(.colors)),
    ("list-note", OpenList(.note, selection: 1)),
    ("list-trip", OpenList(.trip, selection: 2)),
    ("list-work", OpenList(.work, selection: 1)),
    ("list-evening", OpenList(.evening)),
    ("list-evening-dark", OpenList(.evening, isDark: true)),
    ("list-morning-dark", OpenList(.morning, selection: 3, isDark: true)),
    ("list-work-dark", OpenList(.work, selection: 2, isDark: true)),
    ("list-trip-dark", OpenList(.trip, isDark: true)),
    ("list-links-dark", OpenList(.links, selection: 2, isDark: true)),
    ("list-colors-dark", OpenList(.colors, selection: 1, isDark: true)),
    ("list-sources-dark", OpenList(.sources, isDark: true)),
    ("list-empty", OpenList([])),
]
for (name, list) in lists { try save(render(list, scale: 4), as: name) }

for (name, isDark, keyboard, clipboard, language) in [
    ("welcome-romanian", false, false, ClipboardAccess.undecided, Language.romanian),
    ("welcome-dark", true, true, .asksEveryTime, .english),
] {
    let model = WelcomeModel(system: WelcomeModel.System(
        startKeyboard: { keyboard }, requestKeyboard: {}, clipboardAccess: { clipboard }, readClipboard: {},
        open: { _ in }, setOpensAtLogin: { _ in }
    )) {}
    let content = WelcomeView(model: model).environment(\.locale, language.locale)
    let window = SmallWindow(title: { "" }, content: NSHostingController(rootView: content))
    try save(render(window, isDark: isDark, scale: 3), as: name)
}

for (name, isDark) in [("settings", false), ("settings-dark", true)] {
    let preferences = Preferences(defaults: UnsavedDefaults(), macLanguage: .english)
    preferences.opening = .press
    try save(render(.settings(for: preferences), isDark: isDark, scale: 3), as: name)
}

for (name, isPaused) in [("glyph", false), ("glyph-paused", true)] {
    try save(render(MenuBarGlyph.image(isPaused: isPaused, language: .english), scale: 24), as: name)
}
try save(render(AppIconArt(side: 256).clipShape(.rect(cornerRadius: 58)), scale: 2), as: "icon")
print("Parts written to \(folder.path(percentEncoded: false))")
