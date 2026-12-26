import FirstMateReadings
import Foundation

public actor DiskProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private var ledger = UsageLedger<DiskBytes>()
    private var drives = DriveLedger()
    private var volumes = MountedVolumes()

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
        return DiskReading(date: census.date, activity: activity, volumes: volumes.current(), apps: apps)
    }
}
