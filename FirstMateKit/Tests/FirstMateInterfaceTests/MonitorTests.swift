import FirstMateMonitoring
import FirstMateReadings
import Foundation
import Testing

struct MonitorTests {
    @Test func oldReadingAsksForNoMoreThanTheLiveSpan() async {
        let probe = HeldUpProbe()
        let history = RequestedHistory()
        let monitor = Monitor(
            lister: NoProcesses(),
            meter: NoCounters(),
            history: history,
            alerts: AlertMonitor(rules: [], history: history, log: history),
            schedule: ReadingSchedule(activity: .zero, sensors: .zero, projects: .zero)
        )
        _ = monitor.follow(probe)

        monitor.start()
        for await _ in probe.ranOut {}

        let wakeUps = await probe.wakeUps
        let starts = await history.starts
        #expect(starts == wakeUps.map { $0 - Monitor.liveSpan })
    }
}

/// Answers two wake-ups with the same reading from long before them, then never answers again.
private actor HeldUpProbe: ReadingProbe {
    nonisolated let group = ReadingGroup.projects
    /// Ends at the third wake-up, by which time both readings have been dealt with.
    nonisolated let ranOut: AsyncStream<Never>
    private let runOut: AsyncStream<Never>.Continuation
    private let unanswered = AsyncStream.makeStream(of: Never.self)
    private(set) var wakeUps: [Date] = []

    init() {
        (ranOut, runOut) = AsyncStream.makeStream()
    }

    func read(_ observation: ProcessObservation) async -> ProjectReading? {
        guard wakeUps.count < 2 else {
            runOut.finish()
            for await _ in unanswered.stream {}
            return nil
        }
        wakeUps.append(observation.census.date)
        return ProjectReading(date: .distantPast, projects: [])
    }
}

private actor RequestedHistory: HistoryStore, AlertLog {
    /// How far back each request for samples reached.
    private(set) var starts: [Date] = []

    func record(_ sample: ReadingSample) {}

    func samples(of reading: ReadingID, since date: Date) -> [ReadingSample] {
        starts.append(date)
        return []
    }

    func record(_ alert: RaisedAlert) {}

    func alerts() -> [RaisedAlert] { [] }
}

private nonisolated struct NoProcesses: ProcessLister {
    func runningProcesses() async -> [ProcessRecord] { [] }
}

private nonisolated struct NoCounters: ResourceMeter {
    func counters(for census: AppCensus) -> ResourceCounters {
        ResourceCounters(processes: [:], coalitions: [:])
    }
}
