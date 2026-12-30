import SwiftUI

/// The one line in a list without copies (LIST-14).
struct EmptyListView: View {
    var body: some View {
        Text(.lipici("Nothing copied yet"))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .frame(height: ListMetrics.rowHeight)
    }
}
