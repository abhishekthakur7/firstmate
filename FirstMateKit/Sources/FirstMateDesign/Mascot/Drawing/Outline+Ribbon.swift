import CoreGraphics
import Foundation

nonisolated extension Outline {
    /// A tapered band along a curve, with a round end, for the tail.
    ///
    /// - Parameters:
    ///   - curve: The four points of a cubic Bézier curve.
    ///   - fur: How far hairs stand up from the edge.
    ///   - part: The stretch of the curve to draw, where 0 is its start and 1 its end.
    static func ribbon(
        along curve: [CGPoint], width: (start: Double, end: Double), fur: Double = 0, part: ClosedRange<Double> = 0...1
    ) -> Outline {
        let steps = fur > 0.4 ? 26 : 14
        var left: [CGPoint] = [], right: [CGPoint] = []
        for step in 0...steps {
            let u = part.lowerBound + (part.upperBound - part.lowerBound) * Double(step) / Double(steps), v = 1 - u
            func position(_ axis: KeyPath<CGPoint, CGFloat>) -> Double {
                v * v * v * curve[0][keyPath: axis] + 3 * v * v * u * curve[1][keyPath: axis]
                    + 3 * v * u * u * curve[2][keyPath: axis] + u * u * u * curve[3][keyPath: axis]
            }
            func slope(_ axis: KeyPath<CGPoint, CGFloat>) -> Double {
                3 * v * v * (curve[1][keyPath: axis] - curve[0][keyPath: axis])
                    + 6 * v * u * (curve[2][keyPath: axis] - curve[1][keyPath: axis])
                    + 3 * u * u * (curve[3][keyPath: axis] - curve[2][keyPath: axis])
            }
            let dx = slope(\.x), dy = slope(\.y), length = max(hypot(dx, dy), 0.001)
            let hair = (step.isMultiple(of: 2) ? -fur / 4 : fur) * min(1, u * 4)
            let half = (width.start + (width.end - width.start) * u) / 2 + hair
            let across = CGPoint(x: -dy / length * half, y: dx / length * half), x = position(\.x), y = position(\.y)
            left.append(CGPoint(x: x + across.x, y: y + across.y))
            right.append(CGPoint(x: x - across.x, y: y - across.y))
        }
        let from = left[steps], to = right[steps]
        let endWidth = width.start + (width.end - width.start) * part.upperBound
        let gap: Double = hypot(to.x - from.x, to.y - from.y)
        return drawn { path in
            path.addLines(between: left)
            path.addRoundEnd(to: to, from: from, radius: max(endWidth, gap) / 2)
            path.addLines(right.reversed())
            path.closeSubpath()
        }
    }
}

private nonisolated extension CGMutablePath {
    func addRoundEnd(to end: CGPoint, from start: CGPoint, radius: Double) {
        let half = CGPoint(x: (end.x - start.x) / 2, y: (end.y - start.y) / 2), reach = hypot(half.x, half.y)
        let side = (radius * radius - reach * reach).squareRoot() / max(reach, 0.001)
        let center = CGPoint(x: start.x + half.x + half.y * side, y: start.y + half.y - half.x * side)
        addArc(
            center: center, radius: radius,
            startAngle: atan2(start.y - center.y, start.x - center.x),
            endAngle: atan2(end.y - center.y, end.x - center.x),
            clockwise: true
        )
    }

    func addLines(_ points: [CGPoint]) {
        for point in points { addLine(to: point) }
    }
}
