import Foundation
@testable import LipiciKit

extension [ListRow] {
    @MainActor
    static func samples(_ count: Int, latest: Int = 0) -> [ListRow] {
        let looks = AppLooks()
        let items = (0..<count).map { number in
            HistoryItem(
                copy: Copy(text: "Text \(number + 1)"),
                app: SourceApp(id: "example.app\(number % 4)", name: "App \(number % 4)", url: nil),
                date: .now
            )
        }
        let latestID = items.indices.contains(latest) ? items[latest].id : nil
        return ListRow.rows(for: items, latest: latestID, looks: looks, language: .english)
    }
}
