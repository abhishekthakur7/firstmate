import FirstMateReadings
import Foundation

public actor DiskProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private var ledger = UsageLedger<DiskBytes>()
    private var drives = DriveLedger()
    /// Several times what healthy disks need, so that the first reading has them.
    private let localVolumes = LastKnown<MountedVolumes>(patience: .milliseconds(500))
    /// Apart from the local ones, which would otherwise disappear along with a network drive that hangs.
    private let networkVolumes = LastKnown<MountedVolumes>(patience: .milliseconds(500))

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
        let mounts = MountPoint.all()
        let local = await volumes(at: mounts.filter(\.isLocal), from: localVolumes)
        let network = await volumes(at: mounts.filter { !$0.isLocal }, from: networkVolumes)
        let volumes = (local + network).sorted {
            $0.isStartup != $1.isStartup ? $0.isStartup : $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
        return DiskReading(date: census.date, activity: activity, volumes: volumes, apps: apps)
    }

    /// The last answer may still list volumes that have been ejected since.
    private func volumes(at mounts: [MountPoint], from known: LastKnown<MountedVolumes>) async -> [Volume] {
        guard !mounts.isEmpty else { return [] }
        let paths = Set(mounts.map(\.path))
        let answer = await known.current { MountedVolumes.lookUp(at: mounts, after: $0) }
        return answer?.list.filter { paths.contains($0.id) } ?? []
    }
}
