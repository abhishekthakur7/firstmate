import CoreGraphics

nonisolated enum Paint: Sendable {
    case flat(CGColor)
    case fade(Gradient, from: CGPoint, to: CGPoint)

    /// Unchecked because `CGGradient` is immutable but not marked as `Sendable`.
    struct Gradient: @unchecked Sendable {
        let colors: CGGradient

        init(_ stops: (location: CGFloat, hex: UInt32)...) {
            self.init(stops.map(\.location), stops.map { Paint.color($0.hex) })
        }

        init(_ hex: UInt32, opacities stops: (location: CGFloat, opacity: Double)...) {
            self.init(stops.map(\.location), stops.map { Paint.color(hex, opacity: $0.opacity) })
        }

        private init(_ locations: [CGFloat], _ colors: [CGColor]) {
            let space = CGColorSpace(name: CGColorSpace.sRGB)
            self.colors = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: locations)!
        }
    }

    static func hex(_ hex: UInt32) -> Paint {
        .flat(color(hex))
    }

    static func fade(_ gradient: Gradient, _ x: Double, _ y: Double, _ endX: Double, _ endY: Double) -> Paint {
        .fade(gradient, from: CGPoint(x: x, y: y), to: CGPoint(x: endX, y: endY))
    }

    private static func color(_ hex: UInt32, opacity: Double = 1) -> CGColor {
        CGColor(
            srgbRed: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            alpha: opacity
        )
    }
}
