import SwiftUI

/// The copied text in one line.
struct RowText: View {
    let kind: CopyKind

    var body: some View {
        switch kind {
        case .text(let line):
            Text(verbatim: line)
        case .link(let before, let domain, let after):
            Text("\(Text(verbatim: before))\(Text(verbatim: domain).bold())\(Text(verbatim: after))")
        case .color(let code, let color, let opacity):
            HStack(spacing: 5) {
                ColorSwatch(color: color, opacity: opacity)
                Text(verbatim: code)
            }
        case .onItsWay:
            Text(verbatim: kind.line).italic()
        }
    }
}
