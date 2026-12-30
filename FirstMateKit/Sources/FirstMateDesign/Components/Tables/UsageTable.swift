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
        /// A closure like `badge` and `figures`, so that only rows on screen work theirs out.
        let icon: () -> Image
        let name: String
        let note: String?
        let badge: () -> String?
        /// One per column, in the same order.
        let figures: () -> [String]
        /// From 0 to 1.
        let share: Double
        let count: String
        /// Called only while the row is open.
        let processes: () -> [ProcessRow]
        /// True when the search matched a process inside.
        let opensForSearch: Bool
        let onClose: () -> Void

        public init(
            id: AnyHashable,
            icon: @escaping () -> Image,
            name: String,
            note: String?,
            badge: @escaping () -> String?,
            figures: @escaping () -> [String],
            share: Double,
            count: String,
            processes: @escaping () -> [ProcessRow],
            opensForSearch: Bool,
            onClose: @escaping () -> Void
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
            self.onClose = onClose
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
        /// False for a row that only accounts for a difference.
        let isSelectable: Bool
        /// Set on a row that stands for others, which it reveals.
        let showMore: (() -> Void)?

        public init(
            id: AnyHashable,
            name: String,
            number: String?,
            note: String?,
            badge: String? = nil,
            figures: [String],
            share: Double,
            isSelectable: Bool = false,
            showMore: (() -> Void)? = nil
        ) {
            self.id = id
            self.name = name
            self.number = number
            self.note = note
            self.badge = badge
            self.figures = figures
            self.share = share
            self.isSelectable = isSelectable
            self.showMore = showMore
        }
    }

    /// Holds an open row's processes, so that drawing the table works them out only once.
    private struct ShownRow: Identifiable {
        let row: Row
        let isOpen: Bool
        /// Empty while the row is closed.
        let processes: [ProcessRow]

        var id: AnyHashable { row.id }
    }

    @Environment(\.theme) private var theme
    @Environment(\.searchQuery) private var searchQuery
    @State private var openRows: Set<AnyHashable> = []
    @State private var rowsClosedDuringSearch: Set<AnyHashable> = []
    @State private var selectedRow: AnyHashable?
    @State private var width: CGFloat = .infinity
    @FocusState private var isFocused: Bool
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
        let shownRows = shownRows
        let selection = visibleSelection(in: shownRows)
        AnyView(theme.tableSection(TableSectionContent(
            title: title,
            detail: detail,
            filter: filter,
            commands: commands(selection),
            hint: selection == nil ? nil : hint,
            rows: AnyView(content(shownRows))
        )))
        .environment(\.showsShareBar, theme.table.hasRoomForShareBar(besideColumns: columns.map(\.width), in: width))
        .keyboardCommands(
            for: self.selection,
            selectedRow: selection,
            outline: { outline(of: shownRows) },
            spoken: { spoken($0, in: shownRows) },
            toggle: { toggle($0, in: shownRows) }
        )
        .onChange(of: searchQuery) { rowsClosedDuringSearch = [] }
    }

    private var shownRows: [ShownRow] {
        rows.map { row in
            let isOpen = row.opensForSearch ? !rowsClosedDuringSearch.contains(row.id) : openRows.contains(row.id)
            return ShownRow(row: row, isOpen: isOpen, processes: isOpen ? row.processes() : [])
        }
    }

    /// Nil while a search or a closed row hides the selection, so that no command can reach a row that is
    /// out of sight.
    private func visibleSelection(in shownRows: [ShownRow]) -> AnyHashable? {
        guard let selectedRow else { return nil }
        let isVisible = shownRows.contains { shown in
            shown.id == selectedRow || shown.processes.contains { $0.id == selectedRow }
        }
        return isVisible ? selectedRow : nil
    }

    private var selection: TableSelection {
        TableSelection(
            row: $selectedRow, isFocused: isFocused, focus: $isFocused, commands: commands, menuItems: menuItems
        )
    }

    private func outline(of shownRows: [ShownRow]) -> TableOutline {
        TableOutline(lines: shownRows.flatMap { shown in
            [TableOutline.Line(id: shown.id, kind: shown.isOpen ? .open : .closed)]
                + shown.processes.filter(\.isSelectable).map {
                    TableOutline.Line(id: $0.id, parent: shown.id, kind: $0.showMore == nil ? .plain : .more)
                }
        })
    }

    private func spoken(_ id: AnyHashable, in shownRows: [ShownRow]) -> String? {
        let decimals = theme.metrics.figureDecimals
        for shown in shownRows {
            let row = shown.row
            if row.id == id {
                let value = row.spokenValue(
                    badge: row.badge(),
                    figures: row.figures(),
                    isOpen: shown.isOpen,
                    columns: columns,
                    decimals: decimals
                )
                return "\(row.name), \(value)"
            }
            if let process = shown.processes.first(where: { $0.id == id }) {
                return "\(process.name), \(process.spokenValue(columns: columns, decimals: decimals))"
            }
        }
        return nil
    }

    private func toggle(_ shown: ShownRow) {
        if shown.row.opensForSearch {
            rowsClosedDuringSearch.formSymmetricDifference([shown.id])
        } else {
            openRows.formSymmetricDifference([shown.id])
        }
        guard shown.isOpen else { return }
        shown.row.onClose()
        // Otherwise the next arrow key would start over from the top of the table.
        if shown.processes.contains(where: { $0.id == selectedRow }) { selectedRow = shown.id }
    }

    private func toggle(_ id: AnyHashable, in shownRows: [ShownRow]) {
        for shown in shownRows {
            if shown.id == id { return toggle(shown) }
            if let process = shown.processes.first(where: { $0.id == id }) { return process.showMore?() ?? () }
        }
    }

    private func content(_ shownRows: [ShownRow]) -> some View {
        LazyVStack(spacing: 0) {
            header
            if rows.isEmpty {
                Text(emptyText).foregroundStyle(theme.palette.secondaryInk).padding(.vertical, 28)
            }
            ForEach(shownRows) { shown in
                UsageTableRow(
                    row: shown.row,
                    columns: columns,
                    barFraction: barFraction(of: shown.row.share),
                    color: color,
                    isOpen: shown.isOpen,
                    selection: selection
                ) {
                    toggle(shown)
                }
                if shown.isOpen {
                    AnyView(theme.processList(ProcessListContent(
                        columns: columns,
                        processes: shown.processes,
                        selection: selection
                    )))
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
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
