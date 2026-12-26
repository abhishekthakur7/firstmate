import SwiftUI

public struct RingGauge: View {
    @Environment(\.theme) private var theme
    private let percent: Double
    private let color: Color

    public init(percent: Double, color: Color) {
        self.percent = percent
        self.color = color
    }

    public var body: some View {
        ZStack {
            Ring(fraction: percent / 100, color: color, thickness: 9)
            Text(percent.formatted(.number.precision(.fractionLength(0))) + "%")
                .font(theme.typography.sectionTitle)
        }
        .frame(width: 80, height: 80)
        .accessibilityElement(children: .combine)
    }
}
