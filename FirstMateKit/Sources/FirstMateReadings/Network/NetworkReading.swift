import Foundation

public struct NetworkReading: Reading {
    public static let id = ReadingID("network")

    public let date: Date
    public let speed: NetworkFigures
    /// Since the previous reading.
    public let moved: NetworkBytes
    /// `nil` while the Mac is offline.
    public let connection: NetworkConnection?
    /// Most traffic first.
    public let apps: [AppUsage<NetworkFigures>]

    public var series: [SeriesID: Double] {
        [
            .networkDown: speed.down,
            .networkUp: speed.up,
            .networkReceived: Double(moved.received),
            .networkSent: Double(moved.sent),
        ]
    }

    public var figuresByApp: [AppIdentity: Double] { apps.figuresByApp(\.total) }

    public init(
        date: Date,
        speed: NetworkFigures,
        moved: NetworkBytes,
        connection: NetworkConnection?,
        apps: [AppUsage<NetworkFigures>]
    ) {
        self.date = date
        self.speed = speed
        self.moved = moved
        self.connection = connection
        self.apps = apps.ranked(by: \.total)
    }
}

extension SeriesID {
    /// Bytes per second.
    public static let networkDown = SeriesID("network.down")
    public static let networkUp = SeriesID("network.up")
    /// Bytes since the previous reading, so that they add up over any stretch of history.
    public static let networkReceived = SeriesID("network.received")
    public static let networkSent = SeriesID("network.sent")
}
