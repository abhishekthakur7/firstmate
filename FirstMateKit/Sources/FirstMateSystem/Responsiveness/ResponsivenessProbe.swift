import FirstMateReadings

public struct ResponsivenessProbe: ReadingProbe {
    public let group = ReadingGroup.activity

    private let windowServer = WindowServerLookup()

    public init() {}

    public func read(_ observation: ProcessObservation) -> ResponsivenessReading? {
        let census = observation.census
        return ResponsivenessReading(
            date: census.date,
            unresponsive: Set(census.processes.map(\.id).filter { windowServer.isUnresponsive($0.pid) })
        )
    }
}
