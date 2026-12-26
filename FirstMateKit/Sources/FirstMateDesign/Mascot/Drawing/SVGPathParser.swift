import CoreGraphics
import Foundation

/// Reads the subset of SVG path data that ``Outline/init(_:)`` describes. Traps on anything else, as every outline is
/// written in the source.
nonisolated struct SVGPathParser {
    private let scanner: Scanner
    private let path = CGMutablePath()
    private var current = CGPoint.zero
    private var subpathStart = CGPoint.zero
    /// The control point of the last command if it was a quadratic curve, which `T` mirrors.
    private var lastControl: CGPoint?

    init(_ text: String) {
        scanner = Scanner(string: text)
        scanner.charactersToBeSkipped = CharacterSet(charactersIn: " ,\n")
    }

    mutating func parse() -> CGPath {
        while let command = scanner.scanCharacter() {
            repeat { add(command) } while hasMoreNumbers && command.lowercased() != "z"
        }
        return path
    }

    private var hasMoreNumbers: Bool {
        let index = scanner.currentIndex
        defer { scanner.currentIndex = index }
        return scanner.scanDouble() != nil
    }

    private mutating func add(_ command: Character) {
        let origin = command.isLowercase ? current : .zero
        var control: CGPoint?
        switch command.lowercased() {
        case "m":
            current = point(from: origin)
            subpathStart = current
            path.move(to: current)
        case "l":
            current = point(from: origin)
            path.addLine(to: current)
        case "h":
            current.x = origin.x + number()
            path.addLine(to: current)
        case "v":
            current.y = origin.y + number()
            path.addLine(to: current)
        case "c":
            let first = point(from: origin), second = point(from: origin)
            current = point(from: origin)
            path.addCurve(to: current, control1: first, control2: second)
        case "q":
            let bend = point(from: origin)
            current = point(from: origin)
            path.addQuadCurve(to: current, control: bend)
            control = bend
        case "t":
            let bend = lastControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
            current = point(from: origin)
            path.addQuadCurve(to: current, control: bend)
            control = bend
        case "a":
            let radii = CGSize(width: number(), height: number())
            _ = number() // The rotation of the axes.
            let isLarge = number() != 0, isClockwise = number() != 0
            let end = point(from: origin)
            addArc(to: end, radii: radii, isLarge: isLarge, isClockwise: isClockwise)
            current = end
        case "z":
            path.closeSubpath()
            current = subpathStart
        default:
            preconditionFailure("Not an SVG path command: \(command)")
        }
        lastControl = control
    }

    /// SVG has radii that are too short to reach the end grow until they do.
    private func addArc(to end: CGPoint, radii: CGSize, isLarge: Bool, isClockwise: Bool) {
        let start = CGPoint(x: current.x / radii.width, y: current.y / radii.height)
        let finish = CGPoint(x: end.x / radii.width, y: end.y / radii.height)
        let half = CGPoint(x: (finish.x - start.x) / 2, y: (finish.y - start.y) / 2)
        let reach = hypot(half.x, half.y), radius = max(reach, 1)
        let side = (isLarge == isClockwise ? -1 : 1) * (radius * radius - reach * reach).squareRoot() / reach
        let center = CGPoint(x: start.x + half.x - half.y * side, y: start.y + half.y + half.x * side)
        path.addArc(
            center: center, radius: radius,
            startAngle: atan2(start.y - center.y, start.x - center.x),
            endAngle: atan2(finish.y - center.y, finish.x - center.x),
            clockwise: !isClockwise,
            transform: CGAffineTransform(scaleX: radii.width, y: radii.height)
        )
    }

    private func point(from origin: CGPoint) -> CGPoint {
        let x = number(), y = number()
        return CGPoint(x: origin.x + x, y: origin.y + y)
    }

    private func number() -> CGFloat {
        guard let number = scanner.scanDouble() else { preconditionFailure("The path ends in the middle of a command") }
        return number
    }
}
