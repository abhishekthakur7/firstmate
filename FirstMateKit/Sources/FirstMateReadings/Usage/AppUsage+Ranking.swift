extension Array {
    /// Largest first, then by name and path. Apps without a figure come last.
    func ranked<Figures>(by value: (Figures) -> Double) -> Self where Element == AppUsage<Figures> {
        // Most apps tie at zero and are compared by name, so each name is extracted from its path only once.
        let entries = map { usage in
            (usage: usage, figure: usage.total.value.map(value) ?? -1, name: usage.app.name)
        }
        let ranked = entries.sorted { first, second in
            if first.figure != second.figure { return first.figure > second.figure }
            if first.name != second.name { return first.name < second.name }
            return first.usage.app.path < second.usage.app.path
        }
        return ranked.map(\.usage)
    }

    /// macOS is passed over, because nobody can quit it and most of its work is on behalf of apps.
    public func leader<Figures>() -> Element? where Element == AppUsage<Figures> {
        first { $0.app != .macOS }
    }

    func figuresByApp<Figures>(_ value: (Figures) -> Double) -> [AppIdentity: Double]
    where Element == AppUsage<Figures> {
        reduce(into: [:]) { figures, usage in figures[usage.app] = usage.total.value.map(value) }
    }
}
