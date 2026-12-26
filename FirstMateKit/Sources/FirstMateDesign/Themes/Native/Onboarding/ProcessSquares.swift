import SwiftUI

/// One square for each process, with lines that lead from every row to a single point.
struct ProcessSquares: View {
    private static let columns = 16
    private static let side: CGFloat = 13
    private static let pitch: CGFloat = 17
    private static let shades = [0.9, 0.55, 0.35, 0.7, 0.45]

    let count: Int
    let color: Color

    var body: some View {
        Canvas { context, size in
            let rows = (count - 1) / Self.columns + 1
            let top = (size.height - CGFloat(rows) * Self.pitch + Self.pitch - Self.side) / 2
            for index in 0..<count {
                let (row, column) = index.quotientAndRemainder(dividingBy: Self.columns)
                let square = CGRect(
                    x: CGFloat(column) * Self.pitch, y: top + CGFloat(row) * Self.pitch,
                    width: Self.side, height: Self.side
                )
                let shade = Self.shades[(index * 7 + row) % Self.shades.count]
                context.fill(Path(roundedRect: square, cornerRadius: 4), with: .color(color.opacity(shade)))
            }
            let end = CGPoint(x: size.width - 4, y: size.height / 2)
            for row in 0..<rows {
                let filled = min(count - row * Self.columns, Self.columns)
                let start = CGPoint(
                    x: CGFloat(filled) * Self.pitch + 6, y: top + CGFloat(row) * Self.pitch + Self.side / 2
                )
                // The line from a short last row runs clear of the squares above it before it curves.
                let turn = CGPoint(x: CGFloat(min(count, Self.columns)) * Self.pitch + 6, y: start.y)
                let line = Path { path in
                    path.move(to: start)
                    path.addLine(to: turn)
                    path.addCurve(
                        to: end, control1: CGPoint(x: turn.x + 45, y: turn.y), control2: CGPoint(x: turn.x + 25, y: end.y)
                    )
                }
                context.stroke(line, with: .color(color.opacity(0.5)), lineWidth: 1.6)
            }
            context.fill(Path(ellipseIn: CGRect(x: end.x - 4, y: end.y - 4, width: 8, height: 8)), with: .color(color))
        }
        .frame(height: 66)
        .accessibilityHidden(true)
    }
}
