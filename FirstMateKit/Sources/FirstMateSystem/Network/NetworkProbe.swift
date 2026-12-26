import FirstMateReadings
import Foundation

public actor NetworkProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private let observer = TrafficObserver()
    private let connection = ConnectionLookup()
    private var interfaces = InterfaceLedger()
    private var traffic = TrafficLedger()

    public init() {}

    public func read(_ observation: ProcessObservation) -> NetworkReading? {
        let census = observation.census
        let activity = interfaces.activity(of: InterfaceCounters.now(), at: .now)
        let apps = traffic.usage(of: observer.latestTraffic(), in: census)
        guard let activity else { return nil }
        return NetworkReading(
            date: census.date,
            speed: activity.speed,
            moved: activity.moved,
            connection: connection.current(),
            apps: apps
        )
    }
}
