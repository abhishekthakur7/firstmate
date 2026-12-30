import SwiftUI

public struct GlanceRow: View {
    @Environment(\.theme) private var theme
    @State private var isHovered = false
    let name: String
    let symbol: String
    let subject: Subject
    let value: String
    let remark: String
    let isProblem: Bool
    let trend: Sparkline
    let isFirst: Bool
    private let open: () -> Void

    public init(
        name: String,
        symbol: String,
        subject: Subject,
        value: String,
        remark: String,
        isProblem: Bool,
        trend: Sparkline,
        isFirst: Bool,
        open: @escaping () -> Void
    ) {
        self.name = name
        self.symbol = symbol
        self.subject = subject
        self.value = value
        self.remark = remark
        self.isProblem = isProblem
        self.trend = trend
        self.isFirst = isFirst
        self.open = open
    }

    public var body: some View {
        Button(action: open) {
            AnyView(theme.glanceRow(self))
                .padding(.horizontal, 6)
                .background {
                    RoundedRectangle(cornerRadius: theme.table.rowRadius).fill(isHovered ? theme.palette.track : .clear)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        // Undoes the inset that the row has for its hover fill, so that it lines up with the card.
        .padding(.horizontal, -6)
        .accessibilityLabel(name)
        .accessibilityValue(isProblem ? "\(figure), needs attention" : figure)
    }

    var figure: String { [value, remark].filter { !$0.isEmpty }.joined(separator: " ") }
}
