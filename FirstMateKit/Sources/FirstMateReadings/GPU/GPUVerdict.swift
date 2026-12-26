public enum GPUVerdict: Equatable, Sendable {
    case unknown
    case easy(mostlyFor: AppIdentity?)
    case appWorkingHard(AppIdentity)
    case busy
    case overloaded(by: AppIdentity?)

    private static let notablePercent = 5.0
    private static let hardWorkPercent = 40.0

    public init(recent samples: [ReadingSample]) {
        let samples = samples.latestHalfMinute()
        guard let load = SeriesSummary(of: .gpuLoad, in: samples)?.average else {
            self = .unknown
            return
        }
        let leader = AppRanking(of: samples).leader
        let hardWorker = leader.flatMap { $0.average >= Self.hardWorkPercent ? $0.app : nil }

        self = switch (load, hardWorker) {
        case (85..., _): .overloaded(by: hardWorker)
        case (40..., let app?): .appWorkingHard(app)
        case (40..., nil): .busy
        default: .easy(mostlyFor: leader.flatMap { $0.average >= Self.notablePercent ? $0.app : nil })
        }
    }

    public var isProblem: Bool { if case .overloaded = self { true } else { false } }
}
