import SwiftUI

public struct UsageTable: View {
    public struct Column {
        let header: ColumnHeader
        let width: CGFloat
        let isInEveryProcessList: Bool

        public init(header: ColumnHeader, width: CGFloat, isInEveryProcessList: Bool) {
            self.header = header
            self.width = width
            self.isInEveryProcessList = isInEveryProcessList
        }
    }

    public struct Row: Identifiable {
        public let id: AnyHashable
        let icon: Image
        let name: String
        let note: String?
        let badge: String?
        /// One per column, in the same order. A closure, so that only rows on screen format theirs.
        let figures: () -> [String]
        /// From 0 to 1.
        let share: Double
        let count: String
        /// Called only while the row is open.
        let processes: () -> [ProcessRow]
        /// True when the search matched a process inside.
        let opensForSearch: Bool

        public init(
            id: AnyHashable,
            icon: Image,
            name: String,
            note: String?,
            badge: String?,
            figures: @escaping () -> [String],
            share: Double,
            count: String,
            processes: @escaping () -> [ProcessRow],
            opensForSearch: Bool
        ) {
            self.id = id
            self.icon = icon
            self.name = name
            self.note = note
            self.badge = badge
            self.figures = figures
            self.share = share
            self.count = count
            self.processes = processes
            self.opensForSearch = opensForSearch
        }
    }

    public struct ProcessRow: Identifiable {
        public let id: AnyHashable
        let name: String
        let number: String?
        let note: String?
        let badge: String?
        let figures: [String]
        let share: Double
        /// False for rows that sum up others.
        let isSelectable: Bool

        public init(
            id: AnyHashable,
            name: String,
            number: String?,
            note: String?,
            badge: String? = nil,
            figures: [String],
            share: Double,
            isSelectable: Bool = false
        ) {
            self.id = id
            self.name = name
            self.number = number
            self.note = note
            self.badge = badge
            self.figures = figures
            self.share = share
            self.isSelectable = isSelectable
        }
    }

    @Environment(\.theme) private var theme
    @Environment(\.searchQuery) private var searchQuery
    @State private var openRows: Set<AnyHashable> = []
    @State private var rowsClosedDuringSearch: Set<AnyHashable> = []
    @State private var selectedRow: AnyHashable?
    private let title: String
    private let detail: String
    private let nameHeader: ColumnHeader
    private let columns: [Column]
    private let shareHeader: ColumnHeader
    private let countHeader: ColumnHeader
    private let rows: [Row]
    private let color: Color
    private let largestShare: Double
    private let emptyText: String
    private let hint: String
    private let filter: TableFilter
    private let commands: (AnyHashable?) -> [TableCommand]
    private let menuItems: (AnyHashable) -> [TableMenuItem]

    public init(
        title: String,
        detail: String,
        nameHeader: ColumnHeader,
        columns: [Column],
        shareHeader: ColumnHeader,
        countHeader: ColumnHeader,
        rows: [Row],
        color: Color,
        largestShare: Double,
        emptyText: String,
        hint: String,
        filter: TableFilter,
        commands: @escaping (AnyHashable?) -> [TableCommand],
        menuItems: @escaping (AnyHashable) -> [TableMenuItem]
    ) {
        self.title = title
        self.detail = detail
        self.nameHeader = nameHeader
        self.columns = columns
        self.shareHeader = shareHeader
        self.countHeader = countHeader
        self.rows = rows
        self.color = color
        self.largestShare = largestShare
        self.emptyText = emptyText
        self.hint = hint
        self.filter = filter
        self.commands = commands
        self.menuItems = menuItems
    }

    public var body: some View {
        let selection = visibleSelection
        AnyView(theme.tableSection(TableSectionContent(
            title: title,
            detail: detail,
            filter: filter,
            commands: commands(selection),
            hint: selection == nil ? nil : hint,
            rows: AnyView(content)
        )))
        .keyboardCommands(selectedRow: selectedRow) { commands(visibleSelection) }
        .onChange(of: searchQuery) { rowsClosedDuringSearch = [] }
    }

    /// Nil while a search or a closed row hides the selection, so that no command can reach a row that is
    /// out of sight.
    private var visibleSelection: AnyHashable? {
        guard let selectedRow else { return nil }
        let isVisible = rows.contains { $0.id == selectedRow }
            || rows.contains { isOpen($0) && $0.processes().contains { $0.id == selectedRow } }
        return isVisible ? selectedRow : nil
    }

    private var selection: TableSelection {
        TableSelection(row: $selectedRow, commands: commands, menuItems: menuItems)
    }

    private func isOpen(_ row: Row) -> Bool {
        row.opensForSearch ? !rowsClosedDuringSearch.contains(row.id) : openRows.contains(row.id)
    }

    private func toggle(_ row: Row) {
        if row.opensForSearch {
            rowsClosedDuringSearch.formSymmetricDifference([row.id])
        } else {
            openRows.formSymmetricDifference([row.id])
        }
    }

    private var content: some View {
        LazyVStack(spacing: 0) {
            header
            if rows.isEmpty {
                Text(emptyText).foregroundStyle(theme.palette.secondaryInk).padding(.vertical, 28)
            }
            ForEach(rows) { row in
                let isOpen = isOpen(row)
                UsageTableRow(
                    row: row,
                    columns: columns,
                    barFraction: barFraction(of: row.share),
                    color: color,
                    isOpen: isOpen,
                    selection: selection
                ) {
                    toggle(row)
                }
                if isOpen {
                    AnyView(theme.processList(ProcessListContent(
                        columns: columns,
                        processes: row.processes(),
                        selection: selection
                    )))
                }
            }
        }
    }

    private var header: some View {
        UsageTableLayout(columns: columns) {
            ColumnHeaderButton(header: nameHeader, alignment: .leading)
                .padding(.leading, theme.table.iconSize + theme.table.chevronSize + 14)
        } figure: { index in
            ColumnHeaderButton(header: columns[index].header, alignment: .trailing)
        } share: {
            ColumnHeaderButton(header: shareHeader, alignment: .leading)
        } count: {
            ColumnHeaderButton(header: countHeader, alignment: .trailing)
        }
        .font(theme.table.headerFont)
        .frame(height: 28)
        .overlay(alignment: .bottom) {
            if theme.table.hasSeparators { theme.palette.line.frame(height: 1) }
        }
    }

    private func barFraction(of share: Double) -> Double {
        switch theme.table.shareScale {
        case .absolute: share
        case .relativeToLargest: share / max(largestShare, .leastNonzeroMagnitude)
        }
    }
}
