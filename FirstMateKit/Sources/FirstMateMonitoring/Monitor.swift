import FirstMateReadings
import Foundation

/// Runs every probe as often as the schedule says for its group, and some only while someone is watching. Probes that
/// are due together share one `ProcessObservation`.
@MainActor
public final class Monitor {
    public nonisolated static let liveSpan: TimeInterval = 240

    /// Lets macOS combine the wake-up with others, and runs probes that are nearly due in the same one.
    private nonisolated static let leeway = Duration.milliseconds(200)

    private typealias Publication = @MainActor () -> Void

    private struct ScheduledProbe {
        let group: ReadingGroup
        let isOnlyForWatching: Bool
        var nextRun: ContinuousClock.Instant
        let read: @MainActor (ProcessObservation) async -> Publication?
        let clear: @MainActor () -> Void
    }

    private let lister: any ProcessLister
    private let meter: any ResourceMeter
    private let history: any HistoryStore
    private let alerts: AlertMonitor
    private var schedule: ReadingSchedule
    private var audience = Audience.glancing
    /// Set from when someone begins watching until the probes for them have been read.
    private var isWatcherWaiting = false
    private var probes: [ScheduledProbe] = []
    private var loop: Task<Void, Never>?
    private var wait: Task<Void, Never>?

    public init(
        lister: any ProcessLister,
        meter: any ResourceMeter,
        history: any HistoryStore,
        alerts: AlertMonitor,
        schedule: ReadingSchedule
    ) {
        self.lister = lister
        self.meter = meter
        self.history = history
        self.alerts = alerts
        self.schedule = schedule
    }

    public func follow<Probe: ReadingProbe>(_ probe: Probe) -> LiveReading<Probe.Output> {
        let live = LiveReading<Probe.Output>()
        let read: @MainActor (ProcessObservation) async -> Publication? = { [history, alerts] observation in
            guard let reading = await probe.read(observation) else { return nil }
            let sample = reading.sample
            if !sample.series.isEmpty { await history.record(sample) }
            // Not from the reading's date: a held-up probe's is old, and reaching back from it would read from disk.
            let recent = await history.samples(
                of: Probe.Output.id,
                since: observation.census.date.addingTimeInterval(-Self.liveSpan)
            ).contents
            await alerts.check(reading)
            return { live.update(to: reading, recent: recent) }
        }
        probes.append(ScheduledProbe(
            group: probe.group, isOnlyForWatching: probe.isOnlyForWatching, nextRun: .now, read: read,
            clear: live.clear
        ))
        return live
    }

    public func follow(_ schedule: ReadingSchedule) {
        guard schedule != self.schedule else { return }
        self.schedule = schedule
        // Every probe counts from the same moment, so that groups read equally often share their wake-ups.
        plan(probes.indices, from: .now)
        wait?.cancel()
    }

    public func follow(_ audience: Audience) {
        guard audience != self.audience else { return }
        let changesSchedule = audience == .absent || self.audience == .absent
        // Would be out of date by the time someone watches again.
        if self.audience == .watching { for probe in probes where probe.isOnlyForWatching { probe.clear() } }
        self.audience = audience
        if changesSchedule { plan(probes.indices, from: .now) }
        isWatcherWaiting = audience == .watching
        wait?.cancel()
    }

    public func start() {
        guard loop == nil else { return }
        loop = Task {
            while !Task.isCancelled, let next = nextWakeUp {
                // A task of its own, so that a new schedule can end the wait without ending the loop.
                let wait = Task { _ = try? await Task.sleep(until: next, tolerance: Self.leeway) }
                self.wait = wait
                await wait.value
                await runDueProbes()
            }
        }
    }

    private var nextWakeUp: ContinuousClock.Instant? {
        isWatcherWaiting ? .now : probes.filter(isWanted).map(\.nextRun).min()
    }

    private func isWanted(_ probe: ScheduledProbe) -> Bool {
        audience == .watching || !probe.isOnlyForWatching
    }

    private func plan(_ indices: some Sequence<Int>, from start: ContinuousClock.Instant) {
        let schedule = audience == .absent ? schedule.whileAbsent : schedule
        for index in indices { probes[index].nextRun = start + schedule.interval(of: probes[index].group) }
    }

    private func runDueProbes() async {
        let now = ContinuousClock.now
        let due = probes.indices.filter { probes[$0].nextRun <= now + Self.leeway }
        // Planned before the first reading, so that a schedule that arrives during one is not overwritten.
        plan(due, from: now)
        // Read early for a new watcher, a probe keeps its planned time, which it shares with the rest of its group.
        let early = isWatcherWaiting ? probes.indices.filter { probes[$0].isOnlyForWatching } : []
        isWatcherWaiting = false
        let wanted = Set(due + early).sorted().filter { isWanted(probes[$0]) }
        guard !wanted.isEmpty else { return }
        let observation = ProcessObservation(census: await Self.census(from: lister), meter: meter)
        var publications: [(probe: ScheduledProbe, publish: Publication)] = []
        for index in wanted {
            let probe = probes[index]
            if let publish = await probe.read(observation) { publications.append((probe, publish)) }
        }
        // Published together after all probes are done, so the window and the menu bar draw only once.
        // Whoever was watching may have stopped meanwhile.
        for (probe, publish) in publications where isWanted(probe) { publish() }
    }

    @concurrent
    private nonisolated static func census(from lister: any ProcessLister) async -> AppCensus {
        AppCensus(date: .now, processes: await lister.runningProcesses())
    }
}
