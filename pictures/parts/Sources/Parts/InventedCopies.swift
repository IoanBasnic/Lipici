@testable import LipiciKit
import Foundation

/// A copy that nobody made. The addresses end in ".example", which can never be a real one.
struct InventedCopy {
    let app: InventedApp
    let text: String
    let minutes: Double

    init(_ app: InventedApp, _ text: String, _ minutes: Double = 0) {
        self.app = app
        self.text = text
        self.minutes = minutes
    }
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
