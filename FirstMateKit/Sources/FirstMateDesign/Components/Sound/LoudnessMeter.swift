import SwiftUI

struct LoudnessMeter: View {
    private static let barHeights: [Double] = [0.45, 0.8, 1, 0.6, 0.85, 0.4]
    /// Anything quieter is hardly audible.
    private static let quietestDecibels = -60.0

    @Environment(\.reducesMotion) private var reducesMotion
    let loudness: () -> Double?
    let color: Color
    let height: CGFloat

    var body: some View {
        Group {
            if let loudness = loudness() {
                HStack(spacing: height * 0.14) {
                    ForEach(Self.barHeights.indices, id: \.self) { index in
                        Capsule().frame(
                            width: height * 0.16,
                            height: height * max(0.16, Self.barHeights[index] * Self.level(of: loudness))
                        )
                    }
                }
                .animation(reducesMotion ? nil : .linear(duration: 0.08), value: loudness)
            } else {
                Image(systemName: "waveform").font(.system(size: height * 0.85, weight: .medium))
            }
        }
        .foregroundStyle(color)
        .frame(width: height * 1.7, height: height, alignment: .leading)
        .accessibilityHidden(true)
    }

    private static func level(of loudness: Double) -> Double {
        guard loudness > 0 else { return 0 }
        return min(max(1 - 20 * log10(loudness) / quietestDecibels, 0), 1)
    }
}
