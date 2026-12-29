@testable import LipiciKit
import SwiftUI

/// Apps that do not exist, so that the pictures show nobody else's name or icon.
enum InventedApp: String, CaseIterable {
    case chat = "Chat"
    case browser = "Browser"
    case notebook = "Notebook"
    case drawing = "Drawing"
    case letters = "Letters"
    case code = "Code"
    case table = "Table"
    case recipes = "Recipes"

    var source: SourceApp {
        SourceApp(id: "example.\(rawValue.lowercased())", name: rawValue, url: nil)
    }

    /// The icon, and the colour that Lipici itself finds in it.
    @MainActor
    var look: AppLook {
        if let look = Self.looks[self] { return look }
        let icon = render(InventedIcon(app: self), scale: 2)
        let look = AppLook(icon: icon, color: IconColor.mainColor(of: icon) ?? IconColor.fixedColor(for: source.id))
        Self.looks[self] = look
        return look
    }

    @MainActor private static var looks: [InventedApp: AppLook] = [:]

    /// The tile from top to bottom.
    var colors: [RGB] {
        switch self {
        case .chat: [RGB(0.66, 0.45, 0.98), RGB(0.48, 0.25, 0.87)]
        case .browser: [RGB(0.36, 0.66, 1.00), RGB(0.12, 0.42, 0.93)]
        case .notebook: [RGB(1.00, 0.80, 0.30), RGB(0.95, 0.62, 0.07)]
        case .drawing: [RGB(1.00, 0.55, 0.36), RGB(0.94, 0.34, 0.16)]
        case .letters: [RGB(0.22, 0.78, 0.80), RGB(0.03, 0.56, 0.64)]
        case .code: [RGB(0.34, 0.34, 0.36), RGB(0.14, 0.14, 0.16)]
        case .table: [RGB(0.35, 0.80, 0.48), RGB(0.12, 0.60, 0.32)]
        case .recipes: [RGB(0.97, 0.42, 0.52), RGB(0.84, 0.18, 0.33)]
        }
    }
}
