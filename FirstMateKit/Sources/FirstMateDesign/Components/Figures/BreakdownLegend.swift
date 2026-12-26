import SwiftUI

struct BreakdownLegend: View {
    @Environment(\.theme) private var theme
    let parts: [Breakdown.Part]
    let iconSize: CGFloat
    let spacing: CGFloat

    var body: some View {
        let half = (parts.count + 1) / 2
        HStack(alignment: .top, spacing: 36) {
            column(parts.prefix(half))
            column(parts.dropFirst(half))
        }
    }

    private func column(_ parts: ArraySlice<Breakdown.Part>) -> some View {
        VStack(spacing: spacing) {
            ForEach(parts) { part in
                HStack(spacing: 8) {
                    Circle().fill(part.color).frame(width: 9, height: 9)
                    Group {
                        if let icon = part.icon { icon.resizable() } else { Color.clear }
                    }
                    .frame(width: iconSize, height: iconSize)
                    Text(part.label)
                    Spacer(minLength: 4)
                    Text(part.value).font(theme.typography.labelValue)
                }
                .font(theme.typography.label)
                .lineLimit(1)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
