import SwiftUI

/// The one arrangement of cells for the header, apps and processes, which keeps their columns aligned.
struct UsageTableLayout<Name: View, FigureCell: View, Share: View, Count: View>: View {
    @Environment(\.theme) private var theme
    let columns: [UsageTable.Column]
    /// Drawn here only by themes that reserve a column for it.
    var quickCommand: TableCommand?
    @ViewBuilder let name: Name
    @ViewBuilder let figure: (Int) -> FigureCell
    @ViewBuilder let share: Share
    @ViewBuilder let count: Count

    var body: some View {
        HStack(spacing: 12) {
            name.frame(maxWidth: .infinity, alignment: .leading)
            figures(inEveryProcessList: true)
            if theme.table.sharePrecedesExtraFigures {
                shareCell
                figures(inEveryProcessList: false)
            } else {
                figures(inEveryProcessList: false)
                shareCell
            }
            count.frame(width: 74, alignment: .trailing)
            if let width = theme.table.quickCommandWidth {
                ZStack {
                    if let quickCommand {
                        QuickCommandButton(
                            command: quickCommand,
                            size: width,
                            ink: theme.palette.problem,
                            fill: theme.palette.card
                        )
                    }
                }
                .frame(width: width)
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 10)
    }

    private var shareCell: some View {
        share.frame(width: theme.table.shareWidth)
    }

    private func figures(inEveryProcessList: Bool) -> some View {
        let shown = Array(columns.enumerated()).filter { $0.element.isInEveryProcessList == inEveryProcessList }
        return ForEach(shown, id: \.offset) { index, column in
            figure(index).frame(width: column.width, alignment: .trailing)
        }
    }
}
