import AppKit

public struct MenuBarPicture {
    private let slots: [MenuBarSlot]
    private let spacing: CGFloat
    public let size: CGSize

    public init(readings: [MenuBarReading], display: MenuBarDisplay, spacing: CGFloat, style: MenuBarStyle) {
        self.spacing = spacing
        slots = if display == .icon || readings.isEmpty {
            [.icon(isStartled: readings.contains(where: \.isProblem), style: style)]
        } else {
            readings.map { reading in
                switch display {
                case .compact: .compact(reading, style: style)
                case .graphs: .graph(reading, style: style)
                case .numbers, .icon: .number(reading, style: style)
                }
            }
        }
        let width = slots.reduce(0) { $0 + $1.size.width + spacing }
        size = CGSize(width: width.rounded(.up), height: MenuBarSlot.fullHeight)
    }

    /// The reading that a press at `x` is for. Nil for the icon, which stands for all readings. A reading drawn on
    /// its own takes every press, even one without the pointer, for which `x` is nil.
    public func reading(at x: CGFloat?) -> MenuBarReading.ID? {
        if slots.count == 1 { return slots[0].id }
        guard let x else { return nil }
        return frames.first { $0.frame.minX - spacing / 2 <= x && x < $0.frame.maxX + spacing / 2 }?.slot.id
    }

    /// A template image while all is well, so that the menu bar picks a colour that suits whatever is behind it.
    public var image: NSImage {
        let image = NSImage(size: size, flipped: false) { [frames] _ in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            for (slot, frame) in frames { slot.draw(frame, context) }
            return true
        }
        image.isTemplate = !slots.contains(where: \.isProblem)
        return image
    }

    private var frames: [(slot: MenuBarSlot, frame: CGRect)] {
        var x = spacing / 2
        return slots.map { slot in
            defer { x += slot.size.width + spacing }
            let y = ((MenuBarSlot.fullHeight - slot.size.height) / 2).rounded(.down)
            return (slot, CGRect(origin: CGPoint(x: x, y: y), size: slot.size))
        }
    }
}
