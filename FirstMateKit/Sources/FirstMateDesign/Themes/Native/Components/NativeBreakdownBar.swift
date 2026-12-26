import SwiftUI

struct NativeBreakdownBar: View {
    let parts: [Breakdown.Part]
    let track: Color
    let height: CGFloat

    var body: some View {
        Canvas { context, size in
            context.clip(to: Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2))
            for segment in BarSegments(parts, width: size.width, gap: 1.5, minimum: 1.5).segments {
                let area = CGRect(x: segment.x, y: 0, width: segment.width, height: size.height)
                context.fill(Path(area), with: .color(segment.part?.color ?? track))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
