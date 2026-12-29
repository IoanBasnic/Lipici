/// The sizes of the list, in points.
enum ListMetrics {
    static let width = 360.0
    static let rowHeight = 46.0
    static let rowSpacing = 3.0
    static let padding = 6.0
    static let iconSize = 26.0
    static let cornerRadius = 16.0

    /// Rows and list share the same centre for their round corners.
    static let rowCornerRadius = cornerRadius - padding

    /// Half a row at the end shows that there is more to see.
    private static let visibleRows = 9.5

    static func height(rowCount: Int) -> Double {
        let rows = Double(max(rowCount, 1))
        let visible = min(rows, visibleRows)
        return visible * rowHeight + (visible.rounded(.up) - 1) * rowSpacing + (rows > visible ? 1 : 2) * padding
    }
}
