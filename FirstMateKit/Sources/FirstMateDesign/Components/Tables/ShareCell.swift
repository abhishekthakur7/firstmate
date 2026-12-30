import SwiftUI

private struct ShowsShareBarKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    /// False in a table too narrow for both the bars and the names.
    var showsShareBar: Bool {
        get { self[ShowsShareBarKey.self] }
        set { self[ShowsShareBarKey.self] = newValue }
    }
}

struct ShareCell: View {
    static let textWidth: CGFloat = 40

    @Environment(\.theme) private var theme
    @Environment(\.showsShareBar) private var showsBar
    let share: Double
    let barFraction: Double
    let color: Color
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 8) {
            if showsBar {
                MeterBar(
                    fraction: barFraction,
                    color: isSelected ? theme.palette.selectedRowInk : color,
                    height: theme.table.shareBarHeight,
                    track: isSelected ? theme.palette.selectedRowInk.opacity(0.28) : nil
                )
            }
            Text(Self.text(share, decimals: theme.metrics.figureDecimals))
                .font(theme.table.figureFont)
                .foregroundStyle(isSelected ? theme.palette.selectedRowInk : theme.palette.secondaryInk)
                .frame(width: Self.textWidth, alignment: .trailing)
        }
    }

    static func text(_ share: Double, decimals: Int) -> String {
        share.formatted(.percent.precision(.fractionLength(share < 0.1 ? decimals : 0)))
    }
}
