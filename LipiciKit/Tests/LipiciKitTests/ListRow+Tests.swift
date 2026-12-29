import Foundation
@testable import LipiciKit

extension [ListRow] {
    @MainActor
    static func samples(_ count: Int) -> [ListRow] {
        let looks = AppLooks()
        let items = (0..<count).map { number in
            HistoryItem(
                copy: Copy(text: "Text \(number + 1)"),
                app: SourceApp(id: "example.app\(number % 4)", name: "App \(number % 4)", url: nil),
                date: .now
            )
        }
        return ListRow.rows(for: items, looks: looks, now: .now)
    }
}
