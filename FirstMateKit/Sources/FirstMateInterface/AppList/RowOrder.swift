import FirstMateReadings

/// The order rows had at one moment. A list keeps to it while the pointer is over it, so that no row moves
/// out from under a click.
struct RowOrder {
    private let apps: [AppIdentity: Int]
    private let processes: [ProcessIdentity: Int]

    init<Figures>(of apps: [AppUsage<Figures>], sortedProcesses: (AppUsage<Figures>) -> [ProcessUsage<Figures>]) {
        self.apps = Dictionary(uniqueKeysWithValues: apps.enumerated().map { ($1.id, $0) })
        processes = Dictionary(
            apps.flatMap { sortedProcesses($0).enumerated().map { ($1.id, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
    }

    /// Newcomers go last, in the order they are given.
    func sorted<Figures>(_ usages: [AppUsage<Figures>]) -> [AppUsage<Figures>] {
        Self.sorted(usages) { apps[$0.id] }
    }

    func sorted<Figures>(_ usages: [ProcessUsage<Figures>]) -> [ProcessUsage<Figures>] {
        Self.sorted(usages) { processes[$0.id] }
    }

    private static func sorted<Element>(_ elements: [Element], by rank: (Element) -> Int?) -> [Element] {
        elements.enumerated()
            .map { (rank: rank($1) ?? .max, position: $0, element: $1) }
            .sorted { ($0.rank, $0.position) < ($1.rank, $1.position) }
            .map(\.element)
    }
}
