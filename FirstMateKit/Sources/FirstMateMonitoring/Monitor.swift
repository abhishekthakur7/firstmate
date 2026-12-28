import FirstMateReadings
import Foundation

/// Runs every probe as often as the schedule says for its group. Probes that are due together share one `ProcessObservation`.
@MainActor
public final class Monitor {
    public nonisolated static let liveSpan: TimeInterval = 240

    /// Lets macOS combine the wake-up with others, and runs probes that are nearly due in the same one.
    private nonisolated static let leeway = Duration.milliseconds(200)

    private typealias Publication = @MainActor () -> Void

    private struct ScheduledProbe {
        let group: ReadingGroup
        var nextRun: ContinuousClock.Instant
        let read: @MainActor (ProcessObservation) async -> Publication?
    }

    private let lister: any ProcessLister
    private let meter: any ResourceMeter
    private let history: any HistoryStore
    private let alerts: AlertMonitor
    private var schedule: ReadingSchedule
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
        probes.append(ScheduledProbe(group: probe.group, nextRun: .now) { [history, alerts] observation in
            guard let reading = await probe.read(observation) else { return nil }
            let sample = reading.sample
            if !sample.series.isEmpty { await history.record(sample) }
            // Not from the reading's date: a held-up probe's is old, and reaching back from it would read from disk.
            let recent = await history.samples(
                of: Probe.Output.id,
                since: observation.census.date.addingTimeInterval(-Self.liveSpan)
            )
            await alerts.check(reading)
            return { live.update(to: reading, recent: recent) }
        })
        return live
    }

    public func follow(_ schedule: ReadingSchedule) {
        guard schedule != self.schedule else { return }
        self.schedule = schedule
        // Every probe counts from the same moment, so that groups read equally often share their wake-ups.
        plan(probes.indices, from: .now)
        wait?.cancel()
    }

    public func start() {
        guard loop == nil else { return }
        loop = Task {
            while !Task.isCancelled, let next = probes.map(\.nextRun).min() {
                // A task of its own, so that a new schedule can end the wait without ending the loop.
                let wait = Task { _ = try? await Task.sleep(until: next, tolerance: Self.leeway) }
                self.wait = wait
                await wait.value
                await runDueProbes()
            }
        }
    }

    private func plan(_ indices: some Sequence<Int>, from start: ContinuousClock.Instant) {
        for index in indices { probes[index].nextRun = start + schedule.interval(of: probes[index].group) }
    }

    private func runDueProbes() async {
        let now = ContinuousClock.now
        let due = probes.indices.filter { probes[$0].nextRun <= now + Self.leeway }
        guard !due.isEmpty else { return }
        // Planned before the first reading, so that a schedule that arrives during one is not overwritten.
        plan(due, from: now)
        let observation = ProcessObservation(census: await Self.census(from: lister), meter: meter)
        var publications: [Publication] = []
        for index in due {
            if let publication = await probes[index].read(observation) { publications.append(publication) }
        }
        // Published together after all probes are done, so the window and the menu bar draw only once.
        for publish in publications { publish() }
    }

    @concurrent
    private nonisolated static func census(from lister: any ProcessLister) async -> AppCensus {
        AppCensus(date: .now, processes: await lister.runningProcesses())
    }
}
