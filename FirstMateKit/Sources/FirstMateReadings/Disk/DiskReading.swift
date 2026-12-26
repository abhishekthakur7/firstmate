import Foundation

public struct DiskReading: Reading {
    public static let id = ReadingID("disk")

    public let date: Date
    /// `nil` when macOS lists no physical drives.
    public let activity: DriveActivity?
    /// The startup disk first.
    public let volumes: [Volume]
    /// Most active first.
    public let apps: [AppUsage<DiskRate>]

    public var startupVolume: Volume? { volumes.first { $0.isStartup } }

    public var series: [SeriesID: Double] {
        guard let activity else { return [:] }
        return [
            .diskReading: activity.rate.reading,
            .diskWriting: activity.rate.writing,
            .diskRead: Double(activity.moved.read),
            .diskWritten: Double(activity.moved.written),
        ]
    }

    public var figuresByApp: [AppIdentity: Double] { apps.figuresByApp(\.total) }

    public init(date: Date, activity: DriveActivity?, volumes: [Volume], apps: [AppUsage<DiskRate>]) {
        self.date = date
        self.activity = activity
        self.volumes = volumes
        self.apps = apps.ranked(by: \.total)
    }
}

extension SeriesID {
    /// Bytes per second.
    public static let diskReading = SeriesID("disk.reading")
    public static let diskWriting = SeriesID("disk.writing")
    /// Bytes since the previous reading, so that they add up over any stretch of history.
    public static let diskRead = SeriesID("disk.read")
    public static let diskWritten = SeriesID("disk.written")
}
