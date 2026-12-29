@testable import LipiciKit
import SwiftUI

/// Draws the icon of an invented app: a coloured tile with a simple white shape.
struct InventedIcon: View {
    let app: InventedApp

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 23)
                .fill(LinearGradient(colors: app.colors.map { Color($0) }, startPoint: .top, endPoint: .bottom))
                .strokeBorder(.white.opacity(0.25), lineWidth: 1.5)
            Canvas { context, _ in draw(in: context) }
        }
        .frame(width: 100, height: 100)
        .padding(4)
    }

    private var ink: GraphicsContext.Shading { .color(Color(app.colors[1])) }

    private func draw(in context: GraphicsContext) {
        switch app {
        case .chat: drawBubble(in: context)
        case .browser: drawBoat(in: context)
        case .notebook: drawNotebook(in: context)
        case .drawing: drawBrush(in: context)
        case .letters: drawLetter(in: context)
        case .code: drawBrackets(in: context)
        case .table: drawTable(in: context)
        case .recipes: drawPot(in: context)
        }
    }

    private func drawBubble(in context: GraphicsContext) {
        context.fill(box(21, 25, 58, 42, radius: 19), with: .color(.white))
        context.fill(shape((33, 58), (29, 79), (52, 64)), with: .color(.white))
        for x in [37.0, 50, 63] {
            context.fill(Path(ellipseIn: CGRect(x: x - 4, y: 42, width: 8, height: 8)), with: ink)
        }
    }

    private func drawBoat(in context: GraphicsContext) {
        var sail = Path()
        sail.move(to: CGPoint(x: 53, y: 18))
        sail.addQuadCurve(to: CGPoint(x: 77, y: 60), control: CGPoint(x: 74, y: 38))
        sail.addLine(to: CGPoint(x: 53, y: 60))
        var smallSail = Path()
        smallSail.move(to: CGPoint(x: 47, y: 28))
        smallSail.addQuadCurve(to: CGPoint(x: 26, y: 60), control: CGPoint(x: 32, y: 48))
        smallSail.addLine(to: CGPoint(x: 47, y: 60))
        var hull = Path()
        hull.move(to: CGPoint(x: 20, y: 66))
        hull.addLine(to: CGPoint(x: 80, y: 66))
        hull.addQuadCurve(to: CGPoint(x: 62, y: 81), control: CGPoint(x: 75, y: 80))
        hull.addLine(to: CGPoint(x: 38, y: 81))
        hull.addQuadCurve(to: CGPoint(x: 20, y: 66), control: CGPoint(x: 25, y: 80))
        context.fill(sail, with: .color(.white))
        context.fill(smallSail, with: .color(.white.opacity(0.78)))
        context.fill(hull, with: .color(.white))
    }

    private func drawNotebook(in context: GraphicsContext) {
        context.fill(box(27, 20, 48, 60, radius: 7), with: .color(.white))
        for (y, end) in [(35.0, 66.0), (47, 66), (59, 56)] { stroke((41, y), (end, y), width: 4.5, ink, in: context) }
        for y in [31.0, 44, 57, 70] { stroke((22, y), (32, y), width: 4, .color(.white), in: context) }
    }

    private func drawBrush(in context: GraphicsContext) {
        var wave = Path()
        wave.move(to: CGPoint(x: 22, y: 72))
        wave.addCurve(to: CGPoint(x: 78, y: 70), control1: CGPoint(x: 38, y: 52), control2: CGPoint(x: 56, y: 92))
        context.stroke(wave, with: .color(.white), style: StrokeStyle(lineWidth: 8, lineCap: .round))
        stroke((74, 22), (50, 48), width: 9, .color(.white), in: context)
        context.fill(Path(ellipseIn: CGRect(x: 38, y: 44, width: 17, height: 17)), with: .color(.white))
    }

    private func drawLetter(in context: GraphicsContext) {
        context.fill(box(19, 29, 62, 44, radius: 7), with: .color(.white))
        stroke((23, 35), (50, 55), (77, 35), width: 5, ink, in: context)
    }

    private func drawBrackets(in context: GraphicsContext) {
        stroke((38, 33), (21, 50), (38, 67), width: 7, .color(.white), in: context)
        stroke((62, 33), (79, 50), (62, 67), width: 7, .color(.white), in: context)
        stroke((55, 27), (45, 73), width: 7, .color(.white), in: context)
    }

    private func drawTable(in context: GraphicsContext) {
        context.fill(box(21, 24, 58, 52, radius: 7), with: .color(.white))
        context.fill(box(27, 29, 46, 7, radius: 1.5), with: ink)
        for y in [41.0, 52, 63] {
            for (x, width) in [(27.0, 14.0), (45, 12), (61, 12)] {
                context.fill(box(x, y, width, 7, radius: 1.5), with: .color(Color(app.colors[1]).opacity(0.7)))
            }
        }
    }

    private func drawPot(in context: GraphicsContext) {
        context.fill(box(26, 48, 48, 29, radius: 9), with: .color(.white))
        context.fill(box(19, 43, 62, 8, radius: 4), with: .color(.white))
        for x in [39.0, 50, 61] {
            var steam = Path()
            steam.move(to: CGPoint(x: x, y: 36))
            steam.addCurve(to: CGPoint(x: x, y: 20), control1: CGPoint(x: x - 6, y: 31), control2: CGPoint(x: x + 6, y: 26))
            context.stroke(steam, with: .color(.white), style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
        }
    }

    // MARK: Simple shapes

    private func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double, radius: Double) -> Path {
        Path(roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerRadius: radius)
    }

    private func shape(_ points: (Double, Double)...) -> Path {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        path.closeSubpath()
        return path
    }

    private func stroke(
        _ points: (Double, Double)..., width: Double, _ color: GraphicsContext.Shading, in context: GraphicsContext
    ) {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        context.stroke(path, with: color, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }
}
