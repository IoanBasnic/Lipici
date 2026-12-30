@testable import LipiciKit
import Foundation

/// A copy that nobody made. The addresses end in ".example", which can never be a real one.
struct InventedCopy {
    /// Is nil for a copy from another device.
    let app: InventedApp?
    /// The name of the app in another language.
    let appName: String?
    let text: String
    let minutes: Double

    init(_ app: InventedApp?, _ text: String, _ minutes: Double = 0, appName: String? = nil) {
        self.app = app
        self.appName = appName
        self.text = text
        self.minutes = minutes
    }

    var source: SourceApp {
        guard let app else { return .otherDevice }
        return SourceApp(id: app.source.id, name: appName ?? app.source.name, url: nil)
    }

    @MainActor
    var look: AppLook { app?.look ?? AppLooks().look(for: .otherDevice) }
}

extension [InventedCopy] {
    static let morning: Self = [
        .init(.chat, "Meeting moved to 3 pm, can you tell Ana?"),
        .init(.browser, "https://bakery.example/menu?day=friday", 2),
        .init(.drawing, "#FF6B35", 5),
        .init(.notebook, "Water the plants, then call the bakery about the cake", 12),
        .init(.letters, "Lunch with Ana at the lake", 26),
        .init(.table, "Flour 500 g\tButter 250 g\tEggs 4", 62),
        .init(.recipes, "Bake for 35 minutes at 180 °C", 125),
    ]
    static let sources: Self = [
        .init(.letters, "Lunch with Ana at the lake"),
        .init(.chat, "See you on Saturday", 1),
        .init(.notebook, "Water the plants", 8),
    ]
    static let phone: Self = [
        .init(nil, "Table for two at seven"),
        .init(.chat, "Do we need a cake?", 4),
        .init(.letters, "Greetings from the lake", 21),
    ]
    static let romanian: Self = [.init(.chat, "Ne vedem sâmbătă la lac", appName: "Mesaje")]
    static let german: Self = [.init(.recipes, "35 Minuten bei 180 °C backen", appName: "Rezepte")]
    static let french: Self = [.init(.notebook, "Arroser les plantes", appName: "Carnet")]
    static let shopping: Self = [
        .init(.recipes, "Bake for 35 minutes at 180 °C"),
        .init(.notebook, "Buy flour, butter and eggs", 3),
        .init(.table, "Flour 500 g", 7),
    ]
    static let links: Self = [
        .init(.browser, "https://bakery.example/menu"),
        .init(.chat, "https://maps.example/lake/parking", 4),
        .init(.letters, "https://tickets.example/boat/2", 9),
    ]
    static let colors: Self = [
        .init(.drawing, "#FF6B35"),
        .init(.drawing, "#1C7C7D", 1),
        .init(.code, "#F2A91E", 6),
    ]
    static let note: Self = [
        .init(.browser, "https://lake.example"),
        .init(.notebook, "a blanket, two apples", 4),
        .init(.chat, "Ana has the camera", 9),
    ]
    static let trip: Self = [
        .init(.browser, "https://lake.example/boats"),
        .init(.chat, "Ana brings the small camera", 2),
        .init(.notebook, "Blanket, sun cream, two apples", 6),
        .init(.letters, "We meet at the old pier at ten", 14),
        .init(.table, "Train 9:12, platform 4", 20),
    ]
    static let work: Self = [
        .init(.code, "let answer = history.items.first"),
        .init(.browser, "https://docs.example/colours", 3),
        .init(.drawing, "#8E5CF0", 4),
        .init(.chat, "The new icon is ready, have a look", 11),
        .init(.table, "Room 12, second floor", 38),
        .init(.letters, "Thank you for the quick answer", 64),
    ]
    static let evening: Self = [
        .init(.recipes, "Simmer for 20 minutes, then add the basil"),
        .init(.chat, "Can you bring bread?", 5),
        .init(.browser, "https://cinema.example/tonight", 9),
        .init(.notebook, "Books to return on Tuesday", 47),
        .init(.drawing, "#2B2C55", 95),
        .init(.letters, "The keys are under the blue pot", 180),
    ]
}
