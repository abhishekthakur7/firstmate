import SwiftUI

struct PebbleBreakdownBar: View {
    let parts: [Breakdown.Part]
    let track: Color
    let height: CGFloat

    private static let iconSize: CGFloat = 22

    var body: some View {
        Canvas { context, size in
            let segments = BarSegments(parts, width: size.width, gap: size.height / 12 + 1, minimum: size.height / 3).segments
            for (index, segment) in segments.enumerated() {
                let area = CGRect(x: segment.x, y: 0, width: segment.width, height: size.height)
                context.fill(Self.stone(in: area, isEven: index.isMultiple(of: 2)), with: .color(segment.part?.color ?? track))
                if let icon = segment.part?.icon, size.height > Self.iconSize, area.width > Self.iconSize * 1.6 {
                    let inset = (size.height - Self.iconSize) / 2
                    context.draw(icon, in: area.insetBy(dx: (area.width - Self.iconSize) / 2, dy: inset))
                }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }

    /// Neighbours are rounded differently, so that the bar looks like a row of uneven stones.
    private static func stone(in area: CGRect, isEven: Bool) -> Path {
        let full = min(area.width, area.height) / 2
        let flat = full * 0.8
        let radii = RectangleCornerRadii(
            topLeading: isEven ? full : flat,
            bottomLeading: isEven ? flat : full,
            bottomTrailing: isEven ? full : flat,
            topTrailing: isEven ? flat : full
        )
        return Path(roundedRect: area, cornerRadii: radii, style: .continuous)
    }
}
