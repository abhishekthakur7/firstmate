import SwiftUI

struct TimelinePlot {
    let frame: CGRect
    let span: TimeInterval
    /// The value at the top of the frame.
    let ceiling: Double

    func x(at age: TimeInterval) -> CGFloat {
        frame.maxX - frame.width * age / span
    }

    func position(of point: TimelineChart.Point) -> CGPoint {
        CGPoint(x: x(at: point.age), y: frame.maxY - frame.height * min(point.value / ceiling, 1))
    }

    /// Nil to the left and right of the frame.
    func age(at location: CGPoint) -> TimeInterval? {
        guard (frame.minX...frame.maxX).contains(location.x), frame.width > 0 else { return nil }
        return (frame.maxX - location.x) / frame.width * span
    }
}
