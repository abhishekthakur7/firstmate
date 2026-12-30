import FirstMateReadings

/// The order rows had at one moment. A list keeps to it while the pointer moves over it, so that rows do not
/// change places under a click.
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

    /// Newcomers take the places of those that are gone, so that the rest stay where they are, and any others go
    /// last. A place that nobody takes closes up.
    func sorted<Figures>(_ usages: [AppUsage<Figures>]) -> [AppUsage<Figures>] {
        Self.sorted(usages) { apps[$0.id] }
    }

    func sorted<Figures>(_ usages: [ProcessUsage<Figures>]) -> [ProcessUsage<Figures>] {
        Self.sorted(usages) { processes[$0.id] }
    }

    private static func sorted<Element>(_ elements: [Element], by rank: (Element) -> Int?) -> [Element] {
        var places: [Int: Element] = [:]
        var newcomers: ArraySlice<Element> = []
        for element in elements {
            // A process that has moved to another app can bring a rank that is taken there.
            if let rank = rank(element), places[rank] == nil {
                places[rank] = element
            } else {
                newcomers.append(element)
            }
        }
        let placeCount = places.keys.max().map { $0 + 1 } ?? 0
        let ordered = (0..<placeCount).compactMap { places[$0] ?? newcomers.popFirst() }
        return ordered + newcomers
    }
}
