import AppKit
import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct AppTable<Figures: Summable>: View {
    struct Column {
        let id: AppSort.Column
        let title: String
        let width: CGFloat
        var isInEveryProcessList = false
        /// `nil` when macOS does not give the figure.
        let value: (Figures) -> Double?
        let text: (Double) -> String
    }

    /// The figure shares are taken from. The table is sorted by it until the user chooses another column.
    struct RankingColumn {
        let title: String
        let width: CGFloat
        let value: (Figures) -> Double
        let text: (Double) -> String
    }

    private struct Match {
        let usage: AppUsage<Figures>
        /// The processes the search found, or `nil` if the app itself matched or nothing is searched for.
        let processes: Set<ProcessIdentity>?
    }

    /// Identifies the row that stands for the processes of an app that are not shown yet.
    private struct OtherProcesses: Hashable {
        let app: AppIdentity
    }

    private static var fewestProcesses: Int { 6 }
    private static var processesPerStep: Int { 50 }

    @Environment(\.theme) private var theme
    @Environment(\.searchQuery) private var searchQuery
    @Environment(ActionFlow.self) private var actions
    @Environment(Navigation.self) private var navigation
    @Environment(LiveReading<ResponsivenessReading>.self) private var responsiveness
    @AppStorage(MacOSListing.key) private var listsMacOS = MacOSListing.isOnAtFirst
    /// Each page's list has figures of its own, so their type tells the pages apart.
    @AppStorage("appSort.\(Figures.self)") private var sort = AppSort.largestFirst
    @State private var heldOrder: RowOrder?
    @State private var processLimits: [AppIdentity: Int] = [:]
    let apps: [AppUsage<Figures>]
    let ranking: RankingColumn
    let details: [Column]
    let color: Color
    var processor: ProcessorUse?
    /// A word on an app or process that only this page can give.
    var condition: ((ActionTarget) -> String?)?

    var body: some View {
        let matches = matches
        UsageTable(
            title: "Apps",
            detail: summary(of: matches),
            nameHeader: header("App", of: .name),
            columns: columns,
            shareHeader: header("Share", of: .share),
            countHeader: header("Processes", of: .processCount),
            rows: rows(for: matches),
            color: color,
            largestShare: largestShare,
            emptyText: "No app or process matches “\(searchQuery)”.",
            hint: ActionWording(voice: theme.voice).hint,
            filter: TableFilter(title: "macOS processes", hint: "Show or hide macOS itself (⌥⌘P)", isOn: $listsMacOS),
            commands: { id in
                let target = item(withID: id)?.target
                return actions.commands(
                    for: target, isUnresponsive: target.map(responsiveness.isUnresponsive) ?? false
                )
            },
            menuItems: { id in
                item(withID: id).map { item in
                    item.target.menuItems(
                        figure: rankingText(of: item.figures),
                        showOnChart: { navigation.showOnChart(item.target.app) }
                    ) {
                        actions.showOpenFiles(of: item.target)
                    }
                } ?? []
            }
        )
        .holdsRowOrder($heldOrder) { rowOrder(sortedBy: sort) }
        // A row that has joined keeps its place from then on, instead of being dealt a new one with every sample.
        .onChange(of: heldProcesses) {
            if let heldOrder { self.heldOrder = rowOrder(sortedBy: sort, keeping: heldOrder) }
        }
        .onChange(of: searchQuery) { processLimits = [:] }
        .containerValue(\.answersSearch, true)
    }

    /// Empty while no order is held, when nobody needs to know who has come or gone.
    private var heldProcesses: Set<ProcessIdentity> {
        heldOrder == nil ? [] : Set(apps.flatMap { $0.processes.map(\.id) })
    }

    private func header(_ title: String, of column: AppSort.Column) -> ColumnHeader {
        ColumnHeader(title: title, order: sort.column == column ? sort.order : nil) {
            let chosen = sort.choosing(column)
            sort = chosen
            // The pointer is over the table during a click, and the order held for it is that of the old sort.
            if heldOrder != nil { heldOrder = rowOrder(sortedBy: chosen) }
        }
    }

    private var columns: [UsageTable.Column] {
        var columns = [UsageTable.Column(
            header: header(ranking.title, of: .ranking), width: ranking.width, isInEveryProcessList: true
        )]
        columns += details.map {
            UsageTable.Column(
                header: header($0.title, of: $0.id), width: $0.width, isInEveryProcessList: $0.isInEveryProcessList
            )
        }
        if processor != nil {
            // Beside a single figure there is room for it in every process list.
            columns.append(UsageTable.Column(
                header: header(theme.voice.processorColumn, of: .processor),
                width: 72,
                isInEveryProcessList: details.isEmpty
            ))
        }
        return columns
    }

    /// A search looks through macOS as well, so nothing that is running seems to be missing.
    private func listed(_ apps: [AppUsage<Figures>]) -> [AppUsage<Figures>] {
        listsMacOS || !searchQuery.isEmpty ? apps : apps.filter { $0.app != .macOS }
    }

    private var matches: [Match] {
        let sorted = sorted(apps, by: sort)
        // Before any app is left out, because the held order gives the place of a missing one to a newcomer.
        let ordered = listed(heldOrder?.sorted(sorted) ?? sorted)
        guard let search = AppSearch(searchQuery) else { return ordered.map { Match(usage: $0, processes: nil) } }
        return ordered.compactMap { usage in
            switch search.match(usage.app, processes: usage.processes.map(\.process)) {
            case .app: Match(usage: usage, processes: nil)
            case .processes(let matching): Match(usage: usage, processes: matching)
            case nil: nil
            }
        }
    }

    private func item(withID id: AnyHashable?) -> (target: ActionTarget, figures: MeasuredValue<Figures>)? {
        if let app = id?.base as? AppIdentity {
            return apps.first { $0.app == app }.map { (ActionTarget($0), $0.total) }
        }
        if let process = id?.base as? ProcessIdentity {
            for usage in apps {
                if let match = usage.processes.first(where: { $0.id == process }) {
                    return (ActionTarget(process: match.process, of: usage.app), match.figures)
                }
            }
        }
        return nil
    }

    private func summary(of matches: [Match]) -> String {
        guard searchQuery.isEmpty else {
            let matching = matches.reduce(0) { $0 + ($1.processes?.count ?? $1.usage.processes.count) }
            return "\(matches.count) \(matches.count == 1 ? "app" : "apps"), "
                + "\(matching.formatted()) matching \(matching == 1 ? "process" : "processes")"
        }
        let apps = listed(apps)
        let processes = theme.voice.processCount(apps.reduce(0) { $0 + $1.processes.count })
        let others = apps.count { $0.app != .macOS }
        return theme.voice.pick(
            plain: "\(others) \(others == 1 ? "app" : "apps")\(others < apps.count ? " and macOS" : ""), \(processes)",
            terse: "\(apps.count) \(apps.count == 1 ? "app" : "apps"), \(processes)"
        )
    }

    /// - Parameter held: The order the rows are shown in now, for those it knows.
    private func rowOrder(sortedBy sort: AppSort, keeping held: RowOrder? = nil) -> RowOrder {
        let sorted = sorted(apps, by: sort)
        return RowOrder(of: held?.sorted(sorted) ?? sorted) { app in
            let processes = sortedProcesses(of: app, by: sort)
            return held?.sorted(processes) ?? processes
        }
    }

    private func sorted(_ apps: [AppUsage<Figures>], by sort: AppSort) -> [AppUsage<Figures>] {
        sort.sorted(apps, name: \.app.name) { usage in
            if sort.column == .processCount { return Double(usage.processes.count) }
            if sort.column == .processor, let processor { return processor.figures(of: usage.app).value?.percent }
            return figure(in: sort.column, of: usage.total)
        }
    }

    /// A single process has no count of processes, so under that sort the largest come first.
    private func sortedProcesses(of app: AppUsage<Figures>, by sort: AppSort) -> [ProcessUsage<Figures>] {
        let sort = sort.column == .processCount ? .largestFirst : sort
        let processorFigures = sort.column == .processor ? processor?.processes(of: app.app) : nil
        return sort.sorted(app.processes, name: \.process.name) { usage in
            if let processorFigures { return processorFigures[usage.id]?.value?.percent }
            return figure(in: sort.column, of: usage.figures)
        }
    }

    private func figure(in column: AppSort.Column, of figures: MeasuredValue<Figures>) -> Double? {
        guard let figures = figures.value else { return nil }
        guard let detail = details.first(where: { $0.id == column }) else { return ranking.value(figures) }
        return detail.value(figures)
    }

    private var largestShare: Double {
        let grandTotal = grandTotal
        return listed(apps).map { share(of: $0.total.value, in: grandTotal) }.max() ?? 0
    }

    private var grandTotal: Double {
        apps.reduce(0) { $0 + ($1.total.value.map(ranking.value) ?? 0) }
    }

    private func rows(for matches: [Match]) -> [UsageTable.Row] {
        let grandTotal = grandTotal
        return matches.map { row(for: $0, grandTotal: grandTotal) }
    }

    private func share(of figures: Figures?, in grandTotal: Double) -> Double {
        guard let figures, grandTotal > 0 else { return 0 }
        return ranking.value(figures) / grandTotal
    }

    private func rankingText(of figures: MeasuredValue<Figures>) -> String {
        figures.text { ranking.text(ranking.value($0)) }
    }

    private func texts(of figures: MeasuredValue<Figures>, processor: ProcessorUse.Figures?) -> [String] {
        [rankingText(of: figures)] + details.map { detail in
            figures.text { detail.value($0).map(detail.text) ?? "–" }
        }
            + [processor?.text { $0.percent.percent(decimals: theme.metrics.figureDecimals) }].compactMap(\.self)
    }

    private func row(for match: Match, grandTotal: Double) -> UsageTable.Row {
        let app = match.usage
        return UsageTable.Row(
            id: app.id,
            icon: { app.app.icon },
            name: app.app.name,
            note: app.app == .macOS && theme.voice == .plain ? "the system itself" : nil,
            badge: { badge(for: ActionTarget(app)) },
            figures: { texts(of: app.total, processor: processor?.figures(of: app.app)) },
            share: share(of: app.total.value, in: grandTotal),
            count: app.processes.count.formatted(),
            processes: { processRows(of: app, matching: match.processes, grandTotal: grandTotal) },
            opensForSearch: match.processes != nil,
            onClose: { processLimits[app.app] = nil }
        )
    }

    /// An action that is underway says more about a row than its condition does.
    private func badge(for target: ActionTarget) -> String? {
        actions.badge(for: target) ?? responsiveness.badge(for: target) ?? condition?(target)
    }

    private func processRows(
        of app: AppUsage<Figures>,
        matching: Set<ProcessIdentity>?,
        grandTotal: Double
    ) -> [UsageTable.ProcessRow] {
        let mostShown = processLimits[app.app] ?? Self.fewestProcesses
        var sorted = sortedProcesses(of: app, by: sort)
        if let heldOrder { sorted = heldOrder.sorted(sorted) }
        if let matching { sorted.removeAll { !matching.contains($0.id) } }
        let processorFigures = processor?.processes(of: app.app)
        var rows = sorted.prefix(mostShown).map { usage in
            UsageTable.ProcessRow(
                id: usage.id,
                name: usage.process.name,
                number: String(usage.process.id.pid),
                note: ProcessRole(of: usage.process, in: app.app)?.note,
                badge: badge(for: ActionTarget(process: usage.process, of: app.app)),
                figures: texts(
                    of: usage.figures,
                    processor: processorFigures.map { $0[usage.id] ?? .unavailable(.sourceNotReady) }
                ),
                share: share(of: usage.figures.value, in: grandTotal),
                isSelectable: true
            )
        }
        let others = sorted.dropFirst(mostShown)
        if !others.isEmpty {
            let total = MeasuredValue.total(of: others.map(\.figures))
            let processorTotal = processorFigures.map { figures in
                let known = others.compactMap { figures[$0.id] }
                return known.isEmpty ? .unavailable(.sourceNotReady) : ProcessorUse.Figures.total(of: known)
            }
            let next = min(others.count, Self.processesPerStep)
            let count = next < others.count ? "\(next) of \(others.count.formatted())" : "\(next)"
            rows.append(UsageTable.ProcessRow(
                id: OtherProcesses(app: app.app),
                name: "Show \(count) more" + (matching == nil ? "" : " matching"),
                number: nil,
                note: nil,
                figures: texts(of: total, processor: processorTotal),
                share: share(of: total.value, in: grandTotal),
                isSelectable: true,
                showMore: { processLimits[app.app] = mostShown + Self.processesPerStep }
            ))
        }
        if matching != nil { return rows }
        return rows + [unlistedProcessesRow(of: app, grandTotal: grandTotal)].compactMap(\.self)
    }

    /// Accounts for an app whose total is well above what its listed processes add up to. With estimates there
    /// is no such row, because they may fall short on their own.
    private func unlistedProcessesRow(of app: AppUsage<Figures>, grandTotal: Double) -> UsageTable.ProcessRow? {
        let hasEstimates = app.processes.contains { if case .estimated = $0.figures { true } else { false } }
        guard case .measured(let total) = app.total, !hasEstimates, grandTotal > 0 else { return nil }
        let listed = app.processes.reduce(0) { $0 + ($1.figures.value.map(ranking.value) ?? 0) }
        let missing = ranking.value(total) - listed
        guard missing / grandTotal >= 0.01 else { return nil }
        let hasHiddenFigures = app.processes.contains { $0.figures.value == nil }
        return UsageTable.ProcessRow(
            id: "unlisted",
            name: hasHiddenFigures ? "Not listed" : "Just ended",
            number: nil,
            note: hasHiddenFigures ? "Processes macOS only counts together" : "Processes that came and went",
            figures: [ranking.text(missing)] + columns.dropFirst().map { _ in "" },
            share: missing / grandTotal
        )
    }
}
