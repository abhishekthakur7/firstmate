import SwiftUI

public struct FigureTable: View {
    public struct Row: Identifiable {
        let name: String
        let figures: [String]

        public var id: String { name }

        public init(_ name: String, figures: [String]) {
            self.name = name
            self.figures = figures
        }
    }

    @Environment(\.theme) private var theme
    private let headings: [String]
    private let rows: [Row]

    public init(headings: [String], rows: [Row]) {
        self.headings = headings
        self.rows = rows
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            table(figureWidth: 130)
            table(figureWidth: nil)
        }
    }

    /// Without a width, each column is as wide as its longest figure.
    private func table(figureWidth: CGFloat?) -> some View {
        Grid(alignment: .trailing, horizontalSpacing: 12, verticalSpacing: 0) {
            line("", figures: headings, figureWidth: figureWidth)
                .font(theme.table.headerFont)
                .foregroundStyle(theme.palette.secondaryInk)
                .frame(height: 20)
                .accessibilityHidden(true)
            ForEach(rows) { row in
                if theme.table.hasSeparators { theme.palette.line.frame(height: 1) }
                line(row.name, figures: row.figures, figureWidth: figureWidth)
                    .font(theme.table.figureFont)
                    .frame(height: 28)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(row.name)
                    .accessibilityValue(
                        zip(headings, row.figures).map { "\($0) \($1)" }.joined(separator: ", ")
                    )
            }
        }
    }

    private func line(_ name: String, figures: [String], figureWidth: CGFloat?) -> some View {
        GridRow {
            Text(name).font(theme.table.nameFont).frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Array(figures.enumerated()), id: \.offset) { _, figure in
                Text(figure).monospacedDigit().fixedSize().frame(width: figureWidth, alignment: .trailing)
            }
        }
        .lineLimit(1)
    }
}
