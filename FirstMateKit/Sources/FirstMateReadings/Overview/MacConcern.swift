public struct MacConcern: Sendable {
    public enum Cause: Sendable {
        case memory(MemoryVerdict)
        case battery(EnergyVerdict)
        case storage(DiskVerdict)
        case processor(CPUVerdict)
        case graphics(GPUVerdict)
        case heat
    }

    public let cause: Cause
    /// Whether the Mac is already suffering from it, as opposed to still coping.
    public let isProblem: Bool
    /// The app behind it, when one stands out.
    public let app: AppIdentity?

    public var reading: ReadingID {
        switch cause {
        case .memory: MemoryReading.id
        case .battery: EnergyReading.id
        case .storage: DiskReading.id
        case .processor: CPUReading.id
        case .graphics: GPUReading.id
        case .heat: SensorReading.id
        }
    }

    public init?(_ verdict: MemoryVerdict) {
        cause = .memory(verdict)
        isProblem = verdict.isProblem
        switch verdict {
        case .short(let usage), .tight(let usage): app = usage?.app
        case .comfortable, .unknown: return nil
        }
    }

    public init?(_ verdict: EnergyVerdict) {
        guard verdict.situation.isProblem else { return nil }
        cause = .battery(verdict)
        isProblem = true
        app = verdict.leader?.app
    }

    /// Names no app, because the one using the disk now is not necessarily the one that filled it.
    public init?(_ verdict: DiskVerdict) {
        guard [.nearlyFull, .gettingLow].contains(verdict.space) else { return nil }
        cause = .storage(verdict)
        isProblem = verdict.space.isProblem
        app = nil
    }

    public init?(_ verdict: CPUVerdict) {
        cause = .processor(verdict)
        isProblem = verdict.isProblem
        switch verdict {
        case .overloaded(let culprit): app = culprit
        case .appWorkingHard(let culprit): app = culprit
        case .busy: app = nil
        case .steady: return nil
        }
    }

    public init?(_ verdict: GPUVerdict) {
        cause = .graphics(verdict)
        isProblem = verdict.isProblem
        switch verdict {
        case .overloaded(let culprit): app = culprit
        case .appWorkingHard(let culprit): app = culprit
        case .busy: app = nil
        case .easy, .unknown: return nil
        }
    }

    /// A busy chip can safely run hot for a while, so only overheating that macOS reports counts. Names no app,
    /// because the heat may come from the room.
    public init?(_ verdict: SensorVerdict) {
        guard verdict == .overheating else { return nil }
        cause = .heat
        isProblem = true
        app = nil
    }
}
