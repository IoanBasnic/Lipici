import SwiftUI

/// The list as it opens next to the pointer.
struct ListView: View {
    let model: ListModel
    let onPick: (ListRow) -> Void

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                RowStack(model: model, onPick: onPick)
            }
            .scrollIndicators(.never)
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: model.openings) { scroll.scrollTo(model.rows.first?.id, anchor: .bottom) }
            .onChange(of: model.selection) { scroll.scrollTo(model.selectedRow?.id) }
        }
        .modifier(ListSurface())
        .environment(\.locale, model.language.locale)
    }
}
