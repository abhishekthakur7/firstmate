import SwiftUI

/// Takes the place of a chart, at the same height, when there is nothing to draw.
public struct ChartNotice: View {
    @Environment(\.theme) private var theme
    private let mascot: MascotState
    private let title: String
    private let detail: String

    public init(mascot: MascotState, title: String, detail: String) {
        self.mascot = mascot
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        VStack(spacing: 4) {
            Mascot(mascot, size: 88)
            Text(title).font(theme.typography.emphasis)
            Text(detail).font(theme.typography.label).foregroundStyle(theme.palette.secondaryInk)
        }
        .multilineTextAlignment(.center)
        .padding(12)
        .frame(maxWidth: .infinity)
        .frame(height: theme.chart.height + 28)
        .background(theme.palette.well, in: .rect(cornerRadius: theme.metrics.cardRadius * 0.75))
        .accessibilityElement(children: .combine)
    }
}
