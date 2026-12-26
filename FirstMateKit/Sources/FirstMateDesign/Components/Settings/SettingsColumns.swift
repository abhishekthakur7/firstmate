import SwiftUI

/// Two columns of settings where the theme allows it and there is room. Otherwise the second column
/// follows the first.
public struct SettingsColumns<Leading: View, Trailing: View>: View {
    @Environment(\.theme) private var theme
    private let leading: Leading
    private let trailing: Trailing

    public init(@ViewBuilder leading: () -> Leading, @ViewBuilder trailing: () -> Trailing) {
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        let spacing = theme.metrics.cardSpacing
        ColumnPair(spacing: spacing, minimumPairWidth: theme.metrics.settingsPairWidth) {
            VStack(alignment: .leading, spacing: spacing) { leading }
            VStack(alignment: .leading, spacing: spacing) { trailing }
        }
    }
}

private struct ColumnPair: Layout {
    let spacing: CGFloat
    let minimumPairWidth: CGFloat?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.width ?? minimumPairWidth ?? 0
        let column = columnWidth(in: width)
        let heights = subviews.map { $0.sizeThatFits(.init(width: column ?? width, height: nil)).height }
        let height = column == nil
            ? heights.reduce(0, +) + spacing * CGFloat(max(0, heights.count - 1))
            : heights.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var origin = bounds.origin
        let column = columnWidth(in: bounds.width)
        for subview in subviews {
            let size = ProposedViewSize(width: column ?? bounds.width, height: nil)
            subview.place(at: origin, proposal: size)
            if let column {
                origin.x += column + spacing
            } else {
                origin.y += subview.sizeThatFits(size).height + spacing
            }
        }
    }

    /// Nil when both groups share a single column.
    private func columnWidth(in width: CGFloat) -> CGFloat? {
        guard let minimumPairWidth, width >= minimumPairWidth else { return nil }
        return (width - spacing) / 2
    }
}
