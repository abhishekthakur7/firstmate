import AppKit

/// The menu bar item is an `NSImage`, so these are AppKit values.
public struct MenuBarStyle {
    enum Alarm {
        case pill(fill: NSColor, ink: NSColor)
        /// A colour for the whole reading, with a warning mark beside it.
        case marked(NSColor)
    }

    let labelFont: NSFont
    let valueFont: NSFont
    let compactLabelFont: NSFont
    let compactValueFont: NSFont
    let bars: (count: Int, width: CGFloat, gap: CGFloat, radius: CGFloat)
    let alarm: Alarm
}
