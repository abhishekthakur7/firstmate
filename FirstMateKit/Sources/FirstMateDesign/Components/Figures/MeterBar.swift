import SwiftUI

public struct MeterBar: View {
    @Environment(\.theme) private var theme
    private let fraction: Double
    private let color: Color
    private let height: CGFloat
    private let trackColor: Color?

    public init(fraction: Double, color: Color, height: CGFloat, track: Color? = nil) {
        self.fraction = fraction
        self.color = color
        self.height = height
        trackColor = track
    }

    public var body: some View {
        Canvas { context, size in
            let track = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2)
            context.fill(track, with: .color(trackColor ?? theme.palette.track))
            guard fraction > 0 else { return }
            context.clip(to: track)
            let width = max(size.height / 2, size.width * min(fraction, 1))
            let fill = CGRect(x: 0, y: 0, width: width, height: size.height)
            context.fill(Path(roundedRect: fill, cornerRadius: min(width, size.height) / 2), with: .color(color))
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
