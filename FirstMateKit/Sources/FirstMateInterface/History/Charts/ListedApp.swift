import FirstMateReadings

/// An app named in the list beside a chart.
struct ListedApp: Equatable {
    let app: AppIdentity
    /// Nil when the app used nothing, or the ranked samples lack it.
    let average: Double?
}

extension AppRanking {
    /// The leading apps, and `chosen` even when it is not one of them. It then takes the last place of a full list.
    func listed(leaders: Int, atMost limit: Int, including chosen: AppIdentity?) -> [ListedApp] {
        let leading = entries.prefix(min(leaders, limit)).map { ListedApp(app: $0.app, average: $0.average) }
        guard let chosen, !leading.contains(where: { $0.app == chosen }) else { return leading }
        let average = entries.first { $0.app == chosen }?.average
        return leading.prefix(limit - 1) + [ListedApp(app: chosen, average: average)]
    }
}
