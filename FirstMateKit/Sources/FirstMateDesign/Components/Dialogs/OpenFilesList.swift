import SwiftUI

/// Goes inside a `Dialog`. One group is shown as it is; several fold away under their names, with the first open.
public struct OpenFilesList: View {
    public struct Row: Identifiable {
        public let id: AnyHashable
        let title: String
        let detail: String
        let copyTitle: String
        let copy: () -> Void
        let reveal: (() -> Void)?

        public init(
            id: AnyHashable,
            title: String,
            detail: String,
            copyTitle: String,
            copy: @escaping () -> Void,
            reveal: (() -> Void)? = nil
        ) {
            self.id = id
            self.title = title
            self.detail = detail
            self.copyTitle = copyTitle
            self.copy = copy
            self.reveal = reveal
        }
    }

    public struct Section: Identifiable {
        let title: String
        /// A row may stand for several things that are alike, so this can be more than the rows.
        let count: Int
        let rows: [Row]

        public var id: String { title }

        public init(title: String, count: Int, rows: [Row]) {
            self.title = title
            self.count = count
            self.rows = rows
        }
    }

    public struct Group: Identifiable {
        public let id: AnyHashable
        let name: String
        let number: String
        let detail: String
        let sections: [Section]
        let note: String?

        public init(id: AnyHashable, name: String, number: String, detail: String, sections: [Section], note: String?) {
            self.id = id
            self.name = name
            self.number = number
            self.detail = detail
            self.sections = sections.filter { !$0.rows.isEmpty }
            self.note = note
        }
    }

    private static let rowHeight: CGFloat = 42
    private static let titleHeight: CGFloat = 30
    private static let maximumHeight: CGFloat = 340

    @Environment(\.theme) private var theme
    @State private var openGroups: Set<AnyHashable>
    private let groups: [Group]

    public init(_ groups: [Group]) {
        self.groups = groups
        _openGroups = State(initialValue: Set(groups.prefix(1).map(\.id)))
    }

    public var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(groups) { group in
                    if groups.count > 1 { header(of: group) }
                    if groups.count == 1 || openGroups.contains(group.id) { contents(of: group) }
                }
            }
            .padding(.horizontal, 14)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: height)
        .background(theme.palette.well, in: .rect(cornerRadius: theme.metrics.cardRadius))
        .clipShape(.rect(cornerRadius: theme.metrics.cardRadius))
    }

    /// Several groups keep one height, so that the buttons below stay in place when a group opens.
    private var height: CGFloat {
        guard groups.count == 1, let group = groups.first else { return Self.maximumHeight }
        let titles = group.sections.count + (group.note == nil ? 0 : 1)
        let rows = group.sections.reduce(0) { $0 + $1.rows.count }
        return min(CGFloat(titles) * Self.titleHeight + CGFloat(rows) * Self.rowHeight, Self.maximumHeight)
    }

    private func header(of group: Group) -> some View {
        let isOpen = openGroups.contains(group.id)
        return Button { openGroups.formSymmetricDifference([group.id]) } label: {
            HStack(spacing: 8) {
                Image(systemName: "chevron.right")
                    .font(.system(size: theme.table.chevronSize, weight: .semibold))
                    .foregroundStyle(theme.palette.tertiaryInk)
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
                Text(group.name).font(theme.typography.labelValue).truncationMode(.middle)
                Text(group.number).font(theme.typography.caption).foregroundStyle(theme.palette.tertiaryInk)
                Spacer(minLength: 0)
                Text(group.detail).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk).fixedSize()
            }
            .lineLimit(1)
            .frame(height: Self.rowHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
    }

    @ViewBuilder private func contents(of group: Group) -> some View {
        ForEach(group.sections) { section in
            HStack(spacing: 6) {
                Text(section.title).fontWeight(.semibold)
                Text(section.count.formatted()).foregroundStyle(theme.palette.tertiaryInk)
            }
            .font(theme.typography.caption)
            .foregroundStyle(theme.palette.secondaryInk)
            .frame(height: Self.titleHeight, alignment: .bottom)
            .accessibilityAddTraits(.isHeader)
            ForEach(section.rows) { view(for: $0) }
        }
        if let note = group.note {
            Text(note)
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.tertiaryInk)
                .frame(height: Self.titleHeight)
        }
    }

    private func view(for row: Row) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(row.title).font(theme.typography.label)
                Text(row.detail).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
            }
            .truncationMode(.middle)
            .help("\(row.title)\n\(row.detail)")
            Spacer(minLength: 0)
            if let reveal = row.reveal { RevealButton(reveal: reveal) }
            Button(action: row.copy) {
                Image(systemName: "doc.on.doc")
                    .foregroundStyle(theme.palette.tertiaryInk)
                    .frame(width: 24, height: 24)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help(row.copyTitle)
            .accessibilityLabel(row.copyTitle)
        }
        .lineLimit(1)
        .frame(height: Self.rowHeight)
        .overlay(alignment: .bottom) { theme.palette.line.frame(height: 1) }
    }
}
