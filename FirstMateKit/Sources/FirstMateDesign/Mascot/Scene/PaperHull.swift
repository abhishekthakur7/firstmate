import SwiftUI

/// The side of Biscuit's boat, stretched to the width it is given.
struct PaperHull: View {
    var body: some View {
        Canvas { context, size in
            let end = size.height * 1.2, waist = size.height * 0.35
            func drawRail(_ path: CGMutablePath) {
                path.move(to: CGPoint(x: 1, y: 1))
                path.addQuadCurve(to: CGPoint(x: end * 2, y: waist), control: CGPoint(x: end, y: waist))
                path.addLine(to: CGPoint(x: size.width - end * 2, y: waist))
                path.addQuadCurve(to: CGPoint(x: size.width - 1, y: 1), control: CGPoint(x: size.width - end, y: waist))
            }
            let hull = Outline.drawn { path in
                drawRail(path)
                path.addLine(to: CGPoint(x: size.width - end, y: size.height))
                path.addLine(to: CGPoint(x: end, y: size.height))
                path.closeSubpath()
            }
            context.withCGContext { context in
                let sketch = Sketch(context)
                sketch.fill(hull, .hull)
                sketch.stroke(.drawn(drawRail), .hullEdge, 1.6)
            }
        }
        .accessibilityHidden(true)
    }
}
