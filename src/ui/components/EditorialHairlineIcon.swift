import FlotteTypes
import SwiftUI

public struct EditorialHairlineIcon: View {
    public enum Symbol {
        case play
        case pause
        case checkFinish
        case stopSquare
        case expandWindow
        case shrinkToMini
    }

    public let symbol: Symbol
    public let size: CGFloat

    public init(symbol: Symbol, size: CGFloat = 14) {
        self.symbol = symbol
        self.size = size
    }

    public var body: some View {
        Canvas { context, canvasSize in
            let strokeStyle = StrokeStyle(lineWidth: 1.25, lineCap: .round, lineJoin: .round)
            let path = buildPath(in: canvasSize)
            context.stroke(path, with: .color(MonetThemePalette.INK_PRIMARY), style: strokeStyle)
        }
        .frame(width: size, height: size)
    }

    private func buildPath(in rect: CGSize) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        switch symbol {
        case .pause:
            path.move(to: CGPoint(x: w * 0.32, y: h * 0.14))
            path.addLine(to: CGPoint(x: w * 0.32, y: h * 0.86))
            path.move(to: CGPoint(x: w * 0.68, y: h * 0.14))
            path.addLine(to: CGPoint(x: w * 0.68, y: h * 0.86))
        case .play:
            path.move(to: CGPoint(x: w * 0.26, y: h * 0.16))
            path.addLine(to: CGPoint(x: w * 0.80, y: h * 0.50))
            path.addLine(to: CGPoint(x: w * 0.26, y: h * 0.84))
            path.closeSubpath()
        case .checkFinish:
            path.move(to: CGPoint(x: w * 0.16, y: h * 0.54))
            path.addLine(to: CGPoint(x: w * 0.42, y: h * 0.78))
            path.addLine(to: CGPoint(x: w * 0.86, y: h * 0.22))
        case .stopSquare:
            path.addRoundedRect(
                in: CGRect(x: w * 0.18, y: h * 0.18, width: w * 0.64, height: h * 0.64),
                cornerSize: CGSize(width: 1.5, height: 1.5)
            )
        case .expandWindow:
            addExpandArrows(to: &path, width: w, height: h)
        case .shrinkToMini:
            addShrinkArrows(to: &path, width: w, height: h)
        }
        return path
    }

    private func addExpandArrows(to path: inout Path, width w: CGFloat, height h: CGFloat) {
        path.move(to: CGPoint(x: w * 0.56, y: h * 0.16))
        path.addLine(to: CGPoint(x: w * 0.84, y: h * 0.16))
        path.addLine(to: CGPoint(x: w * 0.84, y: h * 0.44))
        path.move(to: CGPoint(x: w * 0.84, y: h * 0.16))
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.84))
        path.move(to: CGPoint(x: w * 0.44, y: h * 0.84))
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.84))
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.56))
    }

    private func addShrinkArrows(to path: inout Path, width w: CGFloat, height h: CGFloat) {
        path.addRoundedRect(
            in: CGRect(x: w * 0.14, y: h * 0.30, width: w * 0.72, height: h * 0.40),
            cornerSize: CGSize(width: 2.5, height: 2.5)
        )
        path.move(to: CGPoint(x: w * 0.34, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.66, y: h * 0.50))
    }
}
