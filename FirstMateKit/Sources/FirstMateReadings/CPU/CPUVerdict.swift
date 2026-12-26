public enum CPUVerdict: Equatable, Sendable {
    case steady
    case appWorkingHard(AppIdentity)
    case busy
    case overloaded(by: AppIdentity?)

    private static let oneFullCore = 100.0

    public init(recent samples: [ReadingSample]) {
        let samples = samples.latestHalfMinute()
        let load = SeriesSummary(of: .cpuTotal, in: samples)?.average ?? 0
        let busiest = AppRanking(of: samples).leader
        let hardWorker = busiest.flatMap { $0.average >= Self.oneFullCore ? $0.app : nil }

        self = switch (load, hardWorker) {
        case (80..., _): .overloaded(by: hardWorker)
        case (_, let app?): .appWorkingHard(app)
        case (40..., nil): .busy
        default: .steady
        }
    }

    public var isProblem: Bool { if case .overloaded = self { true } else { false } }
}
