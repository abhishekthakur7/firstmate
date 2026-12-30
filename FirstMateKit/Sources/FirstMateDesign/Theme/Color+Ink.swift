import AppKit
import SwiftUI

extension Color {
    /// Words and symbols on top of a system colour that follows the user's accent. White, as macOS has it, unless
    /// the colour is too light for it. The bar is 3:1 because macOS's own selection colours do not all reach 4.5:1
    /// with white, and black on a green selection or a blue button would look foreign.
    nonisolated static func ink(on systemColor: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            var fill: NSColor?
            appearance.performAsCurrentDrawingAppearance { fill = systemColor.usingColorSpace(.sRGB) }
            guard let fill else { return .white }
            let whiteContrast = 1.05 / (fill.relativeLuminance + 0.05)
            return whiteContrast >= (appearance.increasesContrast ? 4.5 : 3) ? .white : .black
        })
    }
}

extension NSColor {
    /// As WCAG defines it, for a colour in the sRGB space.
    fileprivate nonisolated var relativeLuminance: Double {
        func linear(_ component: CGFloat) -> Double {
            component <= 0.04045 ? component / 12.92 : pow((component + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(redComponent) + 0.7152 * linear(greenComponent) + 0.0722 * linear(blueComponent)
    }
}
