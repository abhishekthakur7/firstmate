import FirstMateReadings
import Foundation

public actor DiskProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private var ledger = UsageLedger<DiskBytes>()
    private var drives = DriveLedger()
    /// Several times what healthy disks need, so that the first reading has them.
    private let volumes = LastKnown<MountedVolumes>(patience: .milliseconds(500))

    public init() {}

    public func read(_ observation: ProcessObservation) async -> DiskReading? {
        let census = observation.census
        let counters = await observation.counters
        let activity = drives.activity(of: PhysicalDrives.counters(), at: .now)
        guard let apps = ledger.usage(
            processes: counters.processes.mapValues(\.disk),
            coalitions: counters.coalitionTotals(\.disk),
            in: census
        ) else { return nil }
        let mounted = await volumes.current(MountedVolumes.lookUp)?.list ?? []
        return DiskReading(date: census.date, activity: activity, volumes: mounted, apps: apps)
    }
}
