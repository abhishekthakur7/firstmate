import SwiftUI

extension Path {
    /// A curve through every point that never rises above or dips below neighbouring points, so that it
    /// does not suggest values that were not measured.
    static func smooth(through points: [CGPoint]) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for index in points.indices.dropLast() {
                let start = points[index], end = points[index + 1]
                let before = index > 0 ? points[index - 1] : start
                let after = index + 2 < points.count ? points[index + 2] : end
                let bounds = min(start.y, end.y)...max(start.y, end.y)
                let tension = 0.16
                func clamped(_ y: CGFloat) -> CGFloat { min(max(y, bounds.lowerBound), bounds.upperBound) }
                path.addCurve(
                    to: end,
                    control1: CGPoint(
                        x: start.x + (end.x - before.x) * tension,
                        y: clamped(start.y + (end.y - before.y) * tension)
                    ),
                    control2: CGPoint(
                        x: end.x - (after.x - start.x) * tension,
                        y: clamped(end.y - (after.y - start.y) * tension)
                    )
                )
            }
        }
    }

    static func dot(at center: CGPoint, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }

    static func line(from start: CGPoint, to end: CGPoint) -> Path {
        Path { $0.move(to: start); $0.addLine(to: end) }
    }
}
