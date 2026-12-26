import SwiftUI

public struct AppLines: View {
    public struct Line: Identifiable {
        public let id: AnyHashable
        let icon: Image
        let name: String
        let detail: String
        let value: String
        /// Relative to the first line, from 0 to 1.
        let fraction: Double

        public init(id: AnyHashable, icon: Image, name: String, detail: String, value: String, fraction: Double) {
            self.id = id
            self.icon = icon
            self.name = name
            self.detail = detail
            self.value = value
            self.fraction = fraction
        }
    }

    private static let widestTitle: CGFloat = 280
    private static let shortestBar: CGFloat = 56

    @Environment(\.theme) private var theme
    private let lines: [Line]
    private let color: Color

    public init(_ lines: [Line], color: Color) {
        self.lines = lines
        self.color = color
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(lines) { line in
                HStack(spacing: 9) {
                    line.icon.resizable().frame(width: theme.table.iconSize, height: theme.table.iconSize)
                    // A width that does not depend on the text keeps the bars of all lines equally long.
                    title(of: line)
                        .frame(maxWidth: Self.widestTitle, alignment: .leading)
                        .layoutPriority(1)
                    Spacer(minLength: 0).layoutPriority(-1)
                    MeterBar(fraction: line.fraction, color: color, height: theme.table.shareBarHeight)
                        .frame(minWidth: Self.shortestBar, maxWidth: theme.table.shareWidth)
                    Text(line.value).font(theme.table.figureFont).frame(width: 64, alignment: .trailing)
                }
                .lineLimit(1)
                .frame(height: theme.table.rowHeight)
                .overlay(alignment: .top) {
                    if theme.table.hasSeparators, line.id != lines.first?.id { theme.palette.line.frame(height: 1) }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func title(of line: Line) -> some View {
        let name = Text(line.name).font(theme.table.nameFont)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 9) {
                name
                Text(line.detail).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
            }
            name
        }
    }
}
