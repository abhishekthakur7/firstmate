public enum GPUVerdict: Equatable, Sendable {
    case unknown
    case easy(mostlyFor: AppIdentity?)
    case appWorkingHard(AppIdentity)
    case busy
    case overloaded(by: AppIdentity?)

    private static let overloadedLoad = HeldLevel(enter: 85, leave: 75)
    private static let busyLoad = HeldLevel(enter: 40, leave: 30)
    private static let hardWork = HeldLevel(enter: 40, leave: 30)
    private static let notableUse = HeldLevel(enter: 5, leave: 3)

    public init(recent samples: [ReadingSample]) {
        self = if SeriesSummary(of: .gpuLoad, in: samples.latestHalfMinute()) == nil {
            .unknown
        } else if Self.overloadedLoad.isHeld(by: .gpuLoad, in: samples) {
            .overloaded(by: Self.hardWork.leader(in: samples))
        } else if Self.busyLoad.isHeld(by: .gpuLoad, in: samples) {
            Self.hardWork.leader(in: samples).map(Self.appWorkingHard) ?? .busy
        } else {
            .easy(mostlyFor: Self.notableUse.leader(in: samples))
        }
    }

    public var isProblem: Bool { if case .overloaded = self { true } else { false } }
}
