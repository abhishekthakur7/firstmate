import SwiftUI

struct ShareCell: View {
    @Environment(\.theme) private var theme
    let share: Double
    let barFraction: Double
    let color: Color
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 8) {
            MeterBar(
                fraction: barFraction,
                color: isSelected ? theme.palette.actionInk : color,
                height: theme.table.shareBarHeight,
                track: isSelected ? theme.palette.actionInk.opacity(0.28) : nil
            )
            Text(label)
                .font(theme.table.figureFont)
                .foregroundStyle(isSelected ? theme.palette.actionInk : theme.palette.secondaryInk)
                .frame(width: 40, alignment: .trailing)
        }
    }

    private var label: String {
        let decimals = theme.metrics.figureDecimals
        return share.formatted(.percent.precision(.fractionLength(share < 0.1 ? decimals : 0)))
    }
}
