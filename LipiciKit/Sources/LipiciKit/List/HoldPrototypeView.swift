import SwiftUI

/// Stands in for the list until step 3.
struct HoldPrototypeView: View {
    var body: some View {
        Text("You held ⌘V. Press Return to paste, or Esc to close.")
            .padding()
            .background(.background, in: .rect(cornerRadius: 12))
    }
}
