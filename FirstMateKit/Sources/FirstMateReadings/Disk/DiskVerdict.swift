public struct DiskVerdict: Sendable {
    public enum Space: Sendable {
        case plenty
        case gettingLow
        case nearlyFull
        case unknown

        private static let gigabyte = 1_000_000_000.0

        /// A small share of a large disk is still plenty, so both the share and the amount count.
        init(on volume: Volume?) {
            guard let volume, volume.total > 0 else {
                self = .unknown
                return
            }
            let share = volume.free / volume.total
            self = if volume.free < 10 * Self.gigabyte || share < 0.05 && volume.free < 50 * Self.gigabyte {
                .nearlyFull
            } else if volume.free < 25 * Self.gigabyte || share < 0.15 && volume.free < 100 * Self.gigabyte {
                .gettingLow
            } else {
                .plenty
            }
        }

        public var isProblem: Bool { self == .nearlyFull }
    }

    public let space: Space
    /// `nil` while no app uses the disk enough to mention.
    public let busiest: AppIdentity?

    private static let notableBytesPerSecond = 1_000_000.0

    public init(startupVolume: Volume?, recent samples: [ReadingSample]) {
        space = Space(on: startupVolume)
        busiest = AppRanking(of: samples.latestHalfMinute()).entries.first
            .flatMap { $0.average >= Self.notableBytesPerSecond ? $0.app : nil }
    }
}
