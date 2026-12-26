public enum NetworkVerdict: Equatable, Sendable {
    case offline
    case quiet
    /// Up to two apps, most traffic first.
    case light(mostly: [AppIdentity])
    case appMovingALot(AppIdentity)
    case busy

    /// Bytes per second.
    private static let quietBelow = 50_000.0
    private static let busyFrom = 5_000_000.0

    public init(recent samples: [ReadingSample], isConnected: Bool) {
        let samples = samples.latestHalfMinute()
        let speed = [SeriesID.networkDown, .networkUp]
            .reduce(0) { $0 + (SeriesSummary(of: $1, in: samples)?.average ?? 0) }
        let leaders = AppRanking(of: samples).entries

        self = if !isConnected {
            .offline
        } else if speed < Self.quietBelow {
            .quiet
        } else if speed < Self.busyFrom {
            .light(mostly: leaders.prefix(2).filter { $0.average >= speed / 5 }.map(\.app))
        } else if let first = leaders.first, first.average >= speed / 2 {
            .appMovingALot(first.app)
        } else {
            .busy
        }
    }
}
