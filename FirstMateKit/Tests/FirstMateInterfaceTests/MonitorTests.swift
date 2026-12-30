import FirstMateMonitoring
import FirstMateReadings
import Foundation
import Testing

struct MonitorTests {
    @Test func oldReadingAsksForNoMoreThanTheLiveSpan() async {
        let probe = HeldUpProbe()
        let history = RequestedHistory()
        let monitor = monitor(
            ReadingSchedule(activity: .zero, sensors: .zero, projects: .zero), history: history
        )
        _ = monitor.follow(probe)

        monitor.start()
        for await _ in probe.ranOut {}

        let wakeUps = await probe.wakeUps
        let starts = await history.starts
        #expect(starts == wakeUps.map { $0 - Monitor.liveSpan })
    }

    @Test func probeForWatchingIsReadOnlyFromWhenSomeoneWatches() async {
        let steady = CountingProbe(group: .projects)
        let forWatching = CountingProbe(group: .activity, isOnlyForWatching: true)
        // Longer than the test runs, so that only the arrival of someone watching can have it read.
        let monitor = monitor(ReadingSchedule(activity: .seconds(3600), sensors: .zero, projects: .zero))
        _ = monitor.follow(steady)
        _ = monitor.follow(forWatching)

        monitor.start()
        await steady.reads(3)
        let early = await forWatching.count
        #expect(early == 0)

        monitor.follow(.watching)
        await forWatching.reads(1)
    }

    @Test func probeForWatchingSharesWakeUpsOfItsGroupAfterEarlyRead() async {
        let recorded = CountingProbe(group: .activity)
        let forWatching = CountingProbe(group: .activity, isOnlyForWatching: true)
        // Wake-ups less than 200 ms apart are combined, so someone has to begin watching further from both than that.
        let monitor = monitor(ReadingSchedule(activity: .milliseconds(500), sensors: .zero, projects: .zero))
        _ = monitor.follow(recorded)
        _ = monitor.follow(forWatching)
        monitor.start()
        await recorded.reads(1)
        try? await Task.sleep(for: .milliseconds(250))

        monitor.follow(.watching)
        await forWatching.reads(2)

        let shared = await recorded.dates.last
        let last = await forWatching.dates.last
        #expect(last == shared)
    }

    @Test func readingForWatchingIsGoneOnceNobodyWatches() async {
        let monitor = monitor(ReadingSchedule(activity: .seconds(3600), sensors: .zero, projects: .zero))
        let live = monitor.follow(AnsweringProbe())
        monitor.follow(.watching)
        monitor.start()
        while live.snapshot == nil { try? await Task.sleep(for: .milliseconds(1)) }

        monitor.follow(.glancing)
        #expect(live.snapshot == nil)
    }

    @Test func onlyServersAreLookedForLessOftenWhileDisplaySleeps() async {
        let recorded = CountingProbe(group: .activity), servers = CountingProbe(group: .projects)
        let monitor = monitor(ReadingSchedule(activity: .zero, sensors: .zero, projects: .zero))
        _ = monitor.follow(recorded)
        _ = monitor.follow(servers)
        monitor.start()
        await servers.reads(1)

        monitor.follow(.absent)
        // The run that was under way may still include the servers. By the second reading from here it is over.
        await recorded.reads(2)
        let count = await servers.count
        await recorded.reads(3)
        let later = await servers.count
        #expect(later == count)

        monitor.follow(.glancing)
        await servers.reads(1)
    }

    private func monitor(_ schedule: ReadingSchedule, history: RequestedHistory = RequestedHistory()) -> Monitor {
        Monitor(
            lister: NoProcesses(), meter: NoCounters(), history: history,
            alerts: AlertMonitor(rules: [], history: history, log: history), schedule: schedule
        )
    }
}

private actor CountingProbe: ReadingProbe {
    nonisolated let group: ReadingGroup
    nonisolated let isOnlyForWatching: Bool
    private(set) var dates: [Date] = []
    var count: Int { dates.count }

    init(group: ReadingGroup, isOnlyForWatching: Bool = false) {
        self.group = group
        self.isOnlyForWatching = isOnlyForWatching
    }

    func read(_ observation: ProcessObservation) -> ProjectReading? {
        dates.append(observation.census.date)
        return nil
    }

    /// Returns once the probe has been read this many times more.
    func reads(_ more: Int) async {
        let goal = count + more
        while count < goal { try? await Task.sleep(for: .milliseconds(1)) }
    }
}

private nonisolated struct AnsweringProbe: ReadingProbe {
    let group = ReadingGroup.activity
    let isOnlyForWatching = true

    func read(_ observation: ProcessObservation) -> ProjectReading? {
        ProjectReading(date: observation.census.date, projects: [])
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

    func samples(of reading: ReadingID, since date: Date) -> Excerpt<ReadingSample> {
        starts.append(date)
        return .read([])
    }

    func record(_ alert: RaisedAlert) {}

    func alerts() -> Excerpt<RaisedAlert> { .read([]) }
}

private nonisolated struct NoProcesses: ProcessLister {
    func runningProcesses() async -> [ProcessRecord] { [] }
}

private nonisolated struct NoCounters: ResourceMeter {
    func counters(for census: AppCensus) -> ResourceCounters {
        ResourceCounters(processes: [:], coalitions: [:])
    }
}
