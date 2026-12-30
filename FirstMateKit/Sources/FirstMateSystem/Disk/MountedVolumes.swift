import FirstMateReadings
import Foundation

/// The writable volumes among some mount points.
struct MountedVolumes: Sendable {
    /// Asking for the purgeable space takes hundreds of times longer than every other call here.
    private static let purgeableLifetime = Duration.seconds(60)

    private(set) var list: [Volume] = []
    private var purgeable: [String: (bytes: Double, readAt: ContinuousClock.Instant)] = [:]

    /// Blocks for as long as a network drive takes to answer, which can be for ever.
    static func lookUp(at mounts: [MountPoint], after previous: MountedVolumes?) -> MountedVolumes {
        var mounted = previous ?? MountedVolumes()
        mounted.refresh(at: mounts)
        return mounted
    }

    private mutating func refresh(at mounts: [MountPoint]) {
        list = mounts.compactMap { volume(at: URL(filePath: $0.path, directoryHint: .isDirectory)) }
        let mounted = Set(list.map(\.id))
        purgeable = purgeable.filter { mounted.contains($0.key) }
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
