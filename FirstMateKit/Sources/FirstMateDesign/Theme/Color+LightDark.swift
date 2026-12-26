import AppKit
import SwiftUI

extension Color {
    /// Colours as `0xRRGGBB`.
    nonisolated init(light: UInt32, dark: UInt32) {
        self.init(light: NSColor(hex: light), dark: NSColor(hex: dark))
    }

    /// Black in light appearance and white in dark, the way system fills are layered.
    nonisolated static func overlay(light: Double, dark: Double) -> Color {
        Color(light: NSColor(white: 0, alpha: light), dark: NSColor(white: 1, alpha: dark))
    }

    /// Translucent white, for surfaces that sit on glass.
    nonisolated static func veil(light: Double, dark: Double) -> Color {
        Color(light: NSColor(white: 1, alpha: light), dark: NSColor(white: 1, alpha: dark))
    }

    private nonisolated init(light: NSColor, dark: NSColor) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        })
    }
}

extension NSColor {
    fileprivate nonisolated convenience init(hex: UInt32) {
        self.init(
            srgbRed: CGFloat(hex >> 16 & 0xFF) / 255,
            green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
