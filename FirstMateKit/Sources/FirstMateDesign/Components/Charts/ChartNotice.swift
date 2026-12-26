import SwiftUI

/// Takes the place of a chart, at the same height, while there is too little data to draw.
public struct ChartNotice: View {
    @Environment(\.theme) private var theme
    private let title: String
    private let detail: String

    public init(title: String, detail: String) {
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        VStack(spacing: 4) {
            Mascot(.gathering, size: 88)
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
