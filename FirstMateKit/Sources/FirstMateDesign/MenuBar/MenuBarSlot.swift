import AppKit

/// One reading in the menu bar, or the icon, measured and ready to draw.
struct MenuBarSlot {
    private typealias Content = (_ box: CGRect, _ ink: NSColor, _ context: CGContext) -> Void

    /// The height of the menu bar item. An alarm uses all of it, even if the slot is lower.
    static let fullHeight: CGFloat = 22

    /// Nil for the icon.
    let id: MenuBarReading.ID?
    let isProblem: Bool
    let size: CGSize
    /// Draws into a box of the size of the slot.
    let draw: (CGRect, CGContext) -> Void

    static func icon(isStartled: Bool, style: MenuBarStyle) -> MenuBarSlot {
        let glyph = Bundle.module.image(forResource: isStartled ? "menu-bar-glyph-startled" : "menu-bar-glyph")
        let size = CGSize(width: 18, height: 18)
        // The startled cat is a warning in itself.
        return MenuBarSlot(id: nil, isProblem: isStartled, size: size, hasMark: false, style: style) {
            box, ink, context in
            draw(glyph, in: box, ink: ink, context: context)
        }
    }

    static func number(_ reading: MenuBarReading, style: MenuBarStyle) -> MenuBarSlot {
        let label = reading.showsLabelBesideValue ? reading.label : ""
        let labelWidth = label.isEmpty ? 0 : width(of: label, in: style.labelFont) + 4
        let valueWidth = max(
            width(of: reading.value, in: style.valueFont), width(of: reading.widestValue, in: style.valueFont)
        )
        let size = CGSize(width: labelWidth + valueWidth, height: lineHeight(of: style.valueFont))
        return MenuBarSlot(id: reading.id, isProblem: reading.isProblem, size: size, style: style) {
            box, ink, _ in
            let baseline = box.minY - style.valueFont.descender
            draw(label, in: style.labelFont, at: CGPoint(x: box.minX, y: baseline), ink: ink)
            draw(reading.value, in: style.valueFont, at: CGPoint(x: box.minX + labelWidth, y: baseline), ink: ink)
        }
    }

    static func graph(_ reading: MenuBarReading, style: MenuBarStyle) -> MenuBarSlot {
        let bars = style.bars, tallest: CGFloat = 13
        let labelWidth = width(of: reading.label, in: style.labelFont) + 4
        let graphWidth = CGFloat(bars.count) * (bars.width + bars.gap) - bars.gap
        let size = CGSize(width: labelWidth + graphWidth, height: 14)
        return MenuBarSlot(id: reading.id, isProblem: reading.isProblem, size: size, style: style) {
            box, ink, context in
            draw(reading.label, in: style.labelFont, at: CGPoint(x: box.minX, y: box.minY + 1), ink: ink)
            context.setFillColor(ink.cgColor)
            // With fewer levels than bars, the first bars are left out. An empty bar would mean a level of zero.
            for (index, level) in reading.levels.suffix(bars.count).reversed().enumerated() {
                let height = max(1.5, min(level, 1) * tallest)
                let x = box.maxX - bars.width - CGFloat(index) * (bars.width + bars.gap)
                let bar = CGRect(x: x, y: box.minY + 1, width: bars.width, height: height)
                let radius = min(bars.radius, height / 2)
                context.addPath(CGPath(roundedRect: bar, cornerWidth: radius, cornerHeight: radius, transform: nil))
            }
            context.fillPath()
        }
    }

    static func compact(_ reading: MenuBarReading, style: MenuBarStyle) -> MenuBarSlot {
        let value = reading.compactValue
        let labelWidth = width(of: reading.label, in: style.compactLabelFont)
        let valueWidth = width(of: value, in: style.compactValueFont)
        let widestWidth = width(of: reading.widestCompactValue, in: style.compactValueFont)
        let size = CGSize(width: max(labelWidth, valueWidth, widestWidth), height: 19)
        return MenuBarSlot(id: reading.id, isProblem: reading.isProblem, size: size, style: style) {
            box, ink, _ in
            draw(
                reading.label, in: style.compactLabelFont,
                at: CGPoint(x: box.midX - labelWidth / 2, y: box.minY + 11.5), ink: ink
            )
            draw(
                value, in: style.compactValueFont,
                at: CGPoint(x: box.midX - valueWidth / 2, y: box.minY + 2), ink: ink
            )
        }
    }
}

extension MenuBarSlot {
    /// Adds the theme's alarm to the content when there is a problem.
    ///
    /// - Parameter hasMark: Whether a marked alarm adds a warning mark to the colour.
    private init(
        id: MenuBarReading.ID?, isProblem: Bool, size: CGSize, hasMark: Bool = true, style: MenuBarStyle,
        content: @escaping Content
    ) {
        guard isProblem else {
            self.init(id: id, isProblem: false, size: size) { content($0, .labelColor, $1) }
            return
        }
        switch style.alarm {
        case .pill(let fill, let ink):
            let inset: CGFloat = 7
            let padded = CGSize(width: size.width + inset * 2, height: size.height)
            self.init(id: id, isProblem: true, size: padded) { box, context in
                let pill = CGRect(x: box.minX, y: 1, width: box.width, height: Self.fullHeight - 2)
                context.setFillColor(fill.cgColor)
                context.addPath(CGPath(roundedRect: pill, cornerWidth: 9, cornerHeight: 9, transform: nil))
                context.fillPath()
                content(box.insetBy(dx: inset, dy: 0), ink, context)
            }
        case .marked(let color) where !hasMark:
            self.init(id: id, isProblem: true, size: size) { content($0, color, $1) }
        case .marked(let color):
            let mark: CGFloat = 11, gap: CGFloat = 4
            let widened = CGSize(width: size.width + mark + gap, height: size.height)
            self.init(id: id, isProblem: true, size: widened) { box, context in
                let warning = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: nil)
                let markBox = CGRect(x: box.minX, y: (Self.fullHeight - mark) / 2, width: mark, height: mark)
                Self.draw(warning, in: markBox, ink: color, context: context)
                content(CGRect(origin: CGPoint(x: box.minX + mark + gap, y: box.minY), size: size), color, context)
            }
        }
    }

    /// Tinted by hand, because a coloured symbol would fill in its exclamation mark.
    private static func draw(_ shape: NSImage?, in box: CGRect, ink: NSColor, context: CGContext) {
        context.beginTransparencyLayer(in: box, auxiliaryInfo: nil)
        shape?.draw(in: box)
        context.setBlendMode(.sourceIn)
        context.setFillColor(ink.cgColor)
        context.fill(box)
        context.endTransparencyLayer()
    }

    private static func draw(_ text: String, in font: NSFont, at baseline: CGPoint, ink: NSColor) {
        let origin = CGPoint(x: baseline.x, y: baseline.y + font.descender)
        (text as NSString).draw(at: origin, withAttributes: [.font: font, .foregroundColor: ink])
    }

    private static func width(of text: String, in font: NSFont) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    private static func lineHeight(of font: NSFont) -> CGFloat {
        (font.ascender - font.descender).rounded(.up)
    }
}
