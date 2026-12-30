public enum CPUVerdict: Equatable, Sendable {
    case steady
    case appWorkingHard(AppIdentity)
    case busy
    case overloaded(by: AppIdentity?)

    private static let overloadedLoad = HeldLevel(enter: 80, leave: 70)
    private static let busyLoad = HeldLevel(enter: 40, leave: 30)
    /// In percent of one core. A single-threaded job averages just under a full core, so the level sits below one.
    private static let hardWork = HeldLevel(enter: 90, leave: 75)

    public init(recent samples: [ReadingSample]) {
        let hardWorker = Self.hardWork.leader(in: samples)

        self = if Self.overloadedLoad.isHeld(by: .cpuTotal, in: samples) {
            .overloaded(by: hardWorker)
        } else if let hardWorker {
            .appWorkingHard(hardWorker)
        } else if Self.busyLoad.isHeld(by: .cpuTotal, in: samples) {
            .busy
        } else {
            .steady
        }
    }

    public var isProblem: Bool { if case .overloaded = self { true } else { false } }
}
