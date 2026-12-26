import CoreGraphics

/// Draws outlines with paint, in a context whose y axis points down.
nonisolated struct Sketch {
    private static let faintestOpacity = 0.005

    private let context: CGContext

    init(_ context: CGContext) {
        self.context = context
    }

    func fill(_ shape: Outline, _ paint: Paint, opacity: Double = 1) {
        paintArea(paint, opacity: opacity) { context.addPath(shape.path) }
    }

    func stroke(_ line: Outline, _ paint: Paint, _ width: Double, opacity: Double = 1) {
        guard opacity >= Self.faintestOpacity else { return }
        context.setLineWidth(width)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        if case .flat(let color) = paint {
            context.setAlpha(min(opacity, 1))
            context.setStrokeColor(color)
            context.addPath(line.path)
            context.strokePath()
        } else {
            paintArea(paint, opacity: opacity) {
                context.addPath(line.path)
                context.replacePathWithStrokedPath()
            }
        }
    }

    /// Draws with the origin at a point, turned clockwise around it and scaled.
    func at(
        _ x: Double, _ y: Double, turned degrees: Double = 0, scaled: (x: Double, y: Double) = (1, 1), draw: () -> Void
    ) {
        context.saveGState()
        context.concatenate(
            CGAffineTransform(translationX: x, y: y).rotated(by: degrees * .pi / 180).scaledBy(x: scaled.x, y: scaled.y)
        )
        draw()
        context.restoreGState()
    }

    func clipped(to shape: Outline, draw: () -> Void) {
        context.saveGState()
        context.addPath(shape.path)
        context.clip()
        draw()
        context.restoreGState()
    }

    /// Fades everything drawn as one, so that overlapping shapes do not show through each other.
    func faded(_ opacity: Double, draw: () -> Void) {
        guard opacity >= Self.faintestOpacity else { return }
        guard opacity <= 1 - Self.faintestOpacity else { return draw() }
        context.saveGState()
        context.setAlpha(opacity)
        context.beginTransparencyLayer(auxiliaryInfo: nil)
        draw()
        context.endTransparencyLayer()
        context.restoreGState()
    }

    private func paintArea(_ paint: Paint, opacity: Double, addShape: () -> Void) {
        guard opacity >= Self.faintestOpacity else { return }
        context.setAlpha(min(opacity, 1))
        switch paint {
        case .flat(let color):
            context.setFillColor(color)
            addShape()
            context.fillPath()
        case .fade(let gradient, let start, let end):
            context.saveGState()
            addShape()
            context.clip()
            context.drawLinearGradient(
                gradient.colors, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            context.restoreGState()
        }
    }
}
