import FirstMateReadings

public struct ResponsivenessProbe: ReadingProbe {
    public let group = ReadingGroup.activity
    public let isOnlyForWatching = true

    private let windowServer = WindowServerLookup()

    public init() {}

    public func read(_ observation: ProcessObservation) -> ResponsivenessReading? {
        let census = observation.census
        return ResponsivenessReading(
            date: census.date,
            unresponsive: Set(
                ResponsivenessReading.candidates(in: census).map(\.id)
                    .filter { windowServer.isUnresponsive($0.pid) }
            )
        )
    }
}
