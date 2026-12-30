import SwiftUI

/// The leading app of several things, one line for each.
public struct LeaderLines: View {
    public struct Line: Identifiable {
        /// What the app leads in.
        let label: String
        let icon: Image
        let name: String
        let figure: String
        /// Nil for a line that cannot be chosen.
        let choose: (() -> Void)?

        public var id: String { label }

        public init(label: String, icon: Image, name: String, figure: String, choose: (() -> Void)?) {
            self.label = label
            self.icon = icon
            self.name = name
            self.figure = figure
            self.choose = choose
        }
    }

    private static let labelWidth: CGFloat = 70

    @Environment(\.theme) private var theme
    private let lines: [Line]

    public init(_ lines: [Line]) {
        self.lines = lines
    }

    /// All lines change together, so that their figures stay in one place.
    public var body: some View {
        ViewThatFits(in: .horizontal) {
            list { line in
                name(of: line)
                Spacer(minLength: 9)
                Text(line.figure).font(theme.table.figureFont)
            }
            list { line in
                VStack(alignment: .leading, spacing: 0) {
                    name(of: line)
                    Text(line.figure).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func list(@ViewBuilder content: @escaping (Line) -> some View) -> some View {
        VStack(spacing: 0) {
            ForEach(lines) { line in
                CardLine(isFirst: line.id == lines.first?.id, choose: line.choose) {
                    Text(line.label)
                        .font(theme.typography.label)
                        .foregroundStyle(theme.palette.secondaryInk)
                        .frame(width: Self.labelWidth, alignment: .leading)
                    line.icon.resizable().frame(width: theme.table.iconSize, height: theme.table.iconSize)
                    content(line)
                }
            }
        }
    }

    private func name(of line: Line) -> some View {
        Text(line.name).font(theme.table.nameFont)
    }
}
