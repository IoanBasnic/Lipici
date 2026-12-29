import SwiftUI

/// All rows, one below the other.
struct RowStack: View {
    let model: ListModel
    let onPick: (ListRow) -> Void

    var body: some View {
        VStack(spacing: ListMetrics.rowSpacing) {
            ForEach(model.rows) { row in
                Button { onPick(row) } label: {
                    RowView(row: row, isSelected: row.index == model.selection)
                }
                .buttonStyle(.plain)
                .onContinuousHover { phase in
                    if case .active = phase { model.pointerMoved(to: NSEvent.mouseLocation, over: row.index) }
                }
            }
            if model.rows.isEmpty { EmptyListView() }
        }
        .padding(ListMetrics.padding)
        .frame(width: ListMetrics.width)
    }
}
