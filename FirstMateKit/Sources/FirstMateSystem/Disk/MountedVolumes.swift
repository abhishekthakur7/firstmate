import FirstMateReadings
import Foundation

/// Writable volumes that Finder shows.
struct MountedVolumes: Sendable {
    /// Asking for the purgeable space takes hundreds of times longer than every other call here.
    private static let purgeableLifetime = Duration.seconds(60)

    /// The startup disk first.
    private(set) var list: [Volume] = []
    private var purgeable: [String: (bytes: Double, readAt: ContinuousClock.Instant)] = [:]

    /// Blocks for as long as a network drive takes to answer, which can be for ever.
    static func lookUp(after previous: MountedVolumes?) -> MountedVolumes {
        var mounted = previous ?? MountedVolumes()
        mounted.refresh()
        return mounted
    }

    private mutating func refresh() {
        let urls = FileManager.default.mountedVolumeURLs(
            includingResourceValuesForKeys: nil,
            options: .skipHiddenVolumes
        )
        let volumes = (urls ?? []).compactMap { volume(at: $0) }
        let mounted = Set(volumes.map(\.id))
        purgeable = purgeable.filter { mounted.contains($0.key) }
        list = volumes.sorted {
            $0.isStartup != $1.isStartup ? $0.isStartup : $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    private mutating func volume(at url: URL) -> Volume? {
        guard
            let values = try? url.resourceValues(forKeys: [
                .volumeNameKey, .volumeIsReadOnlyKey, .volumeTotalCapacityKey, .volumeAvailableCapacityKey,
            ]),
            values.volumeIsReadOnly != true,
            let total = values.volumeTotalCapacity,
            let empty = values.volumeAvailableCapacity
        else { return nil }
        let purgeable = purgeable(at: url, empty: Double(empty))
        return Volume(
            id: url.path,
            name: values.volumeName ?? url.lastPathComponent,
            total: Double(total),
            free: Double(empty) + purgeable,
            purgeable: purgeable
        )
    }

    private mutating func purgeable(at url: URL, empty: Double) -> Double {
        if let known = purgeable[url.path], .now - known.readAt < Self.purgeableLifetime { return known.bytes }
        let key = URLResourceKey.volumeAvailableCapacityForImportantUsageKey
        let withPurgeable = try? url.resourceValues(forKeys: [key]).volumeAvailableCapacityForImportantUsage
        // Zero on file systems that have no purgeable space, even when they have free space.
        let bytes = max(0, Double(withPurgeable ?? 0) - empty)
        purgeable[url.path] = (bytes, .now)
        return bytes
    }
}
