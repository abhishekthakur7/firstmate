/// The network is left out, because being offline or moving a lot of data is no fault of the Mac.
public enum MacVerdict: Sendable {
    /// Nothing is wrong so far, but readings are still missing.
    case gathering
    /// - Parameter hasConfirmedRoom: False when macOS did not report on memory or storage.
    case steady(hasConfirmedRoom: Bool)
    case coping(MacConcern)
    case inTrouble(MacConcern)

    /// Pass `nil` for a reading that has not arrived yet.
    public init(
        cpu: CPUVerdict?,
        memory: MemoryVerdict?,
        disk: DiskVerdict?,
        gpu: GPUVerdict?,
        energy: EnergyVerdict?,
        sensors: SensorVerdict?
    ) {
        // In order of importance. Being hot or busy passes by itself, so it comes after running out of something.
        let concerns = [
            memory.flatMap { MacConcern($0) },
            energy.flatMap { MacConcern($0) },
            disk.flatMap { MacConcern($0) },
            sensors.flatMap { MacConcern($0) },
            cpu.flatMap { MacConcern($0) },
            gpu.flatMap { MacConcern($0) },
        ].compactMap(\.self)

        if let problem = concerns.first(where: \.isProblem) {
            self = .inTrouble(problem)
        } else if let memory, let disk, cpu != nil {
            self = concerns.first.map(Self.coping)
                ?? .steady(hasConfirmedRoom: Self.hasConfirmedRoom(memory: memory, disk: disk))
        } else {
            self = .gathering
        }
    }

    public var concern: MacConcern? {
        switch self {
        case .gathering, .steady: nil
        case .coping(let concern), .inTrouble(let concern): concern
        }
    }

    private static func hasConfirmedRoom(memory: MemoryVerdict, disk: DiskVerdict) -> Bool {
        if case .comfortable = memory { disk.space == .plenty } else { false }
    }
}
