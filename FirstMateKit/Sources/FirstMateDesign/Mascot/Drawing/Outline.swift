import CoreGraphics

nonisolated struct Outline: @unchecked Sendable {
    /// `CGPath` is only safe to share between threads when nobody holds it as a `CGMutablePath`. The initialisers see
    /// to that.
    let path: CGPath

    private init(path: CGPath) {
        self.path = path
    }

    /// - Parameter svgPath: Path data as in the `d` attribute of an SVG path, without `S` commands and with arcs whose
    ///   axes are not rotated.
    init(_ svgPath: String) {
        var parser = SVGPathParser(svgPath)
        path = parser.parse()
    }

    static func drawn(_ draw: (CGMutablePath) -> Void) -> Outline {
        let path = CGMutablePath()
        draw(path)
        return Outline(path: path)
    }

    static func ellipse(_ x: Double, _ y: Double, _ radiusX: Double, _ radiusY: Double) -> Outline {
        let bounds = CGRect(x: x - radiusX, y: y - radiusY, width: radiusX * 2, height: radiusY * 2)
        return Outline(path: CGPath(ellipseIn: bounds, transform: nil))
    }

    static func circle(_ x: Double, _ y: Double, _ radius: Double) -> Outline {
        ellipse(x, y, radius, radius)
    }

    static func rectangle(_ bounds: CGRect, corner: Double = 0) -> Outline {
        Outline(path: CGPath(roundedRect: bounds, cornerWidth: corner, cornerHeight: corner, transform: nil))
    }

    static func line(_ points: (x: Double, y: Double)...) -> Outline {
        drawn { path in path.addLines(between: points.map { CGPoint(x: $0.x, y: $0.y) }) }
    }

    /// Grows by half of `width` on every side, with round corners.
    func rounded(by width: Double) -> Outline {
        let edge = path.copy(strokingWithWidth: width, lineCap: .round, lineJoin: .round, miterLimit: 1)
        return Outline(path: path.union(edge))
    }

    func union(_ other: Outline) -> Outline {
        Outline(path: path.union(other.path))
    }
}
