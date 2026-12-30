import AppKit
import SwiftUI

extension Color {
    /// Colours as `0xRRGGBB`. `increasedContrast` takes over while the user asks macOS for more contrast.
    nonisolated init(light: UInt32, dark: UInt32, increasedContrast: (light: UInt32, dark: UInt32)? = nil) {
        self.init(
            light: NSColor(hex: light),
            dark: NSColor(hex: dark),
            increasedContrast: increasedContrast.map { (NSColor(hex: $0.light), NSColor(hex: $0.dark)) }
        )
    }

    /// Black in light appearance and white in dark, the way system fills are layered.
    nonisolated static func overlay(
        light: Double,
        dark: Double,
        increasedContrast: (light: Double, dark: Double)? = nil
    ) -> Color {
        Color(
            light: NSColor(white: 0, alpha: light),
            dark: NSColor(white: 1, alpha: dark),
            increasedContrast: increasedContrast.map { (NSColor(white: 0, alpha: $0.light), NSColor(white: 1, alpha: $0.dark)) }
        )
    }

    /// Translucent white, for surfaces that sit on glass.
    nonisolated static func veil(light: Double, dark: Double) -> Color {
        Color(light: NSColor(white: 1, alpha: light), dark: NSColor(white: 1, alpha: dark))
    }

    private nonisolated init(light: NSColor, dark: NSColor, increasedContrast: (light: NSColor, dark: NSColor)? = nil) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let increased = appearance.increasesContrast ? increasedContrast : nil
            return isDark ? increased?.dark ?? dark : increased?.light ?? light
        })
    }
}

extension NSAppearance {
    nonisolated var increasesContrast: Bool {
        let match = bestMatch(from: [
            .aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua,
        ])
        return match == .accessibilityHighContrastAqua || match == .accessibilityHighContrastDarkAqua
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
