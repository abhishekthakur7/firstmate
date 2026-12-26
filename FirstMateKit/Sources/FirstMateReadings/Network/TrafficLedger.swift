import Foundation

public struct TrafficLedger: Sendable {
    private struct Rate {
        let process: ProcessRecord
        let figures: NetworkFigures
    }

    private var previous: ProcessTraffic?
    private var baselines: [ProcessIdentity: NetworkBytes] = [:]
    private var rates: [Rate]?
    private var lastKnown: [Int32: ProcessRecord] = [:]

    public init() {}

    /// Traffic is observed on its own schedule, so the last rates are repeated until a new observation arrives.
    public mutating func usage(of traffic: ProcessTraffic?, in census: AppCensus) -> [AppUsage<NetworkFigures>] {
        let running = census.processes.byPID
        defer { lastKnown = running }
        if traffic?.date != previous?.date { advance(to: traffic, running: running) }
        guard let rates else { return census.usage(processes: [:], coalitions: [:], missing: .sourceNotReady) }

        var processes = Dictionary(uniqueKeysWithValues: census.processes.map { ($0.id, NetworkFigures.zero) })
        var coalitions = census.processesByCoalition.mapValues { _ in NetworkFigures.zero }
        for rate in rates {
            if processes[rate.process.id] != nil { processes[rate.process.id] = rate.figures }
            // This also counts processes that have ended since, which are no longer in `processes`.
            if let coalition = rate.process.coalition, let sum = coalitions[coalition] {
                coalitions[coalition] = sum + rate.figures
            }
        }
        return census.usage(processes: processes, coalitions: coalitions)
    }

    private mutating func advance(to traffic: ProcessTraffic?, running: [Int32: ProcessRecord]) {
        let earlier = previous
        previous = traffic
        guard let traffic else {
            baselines = [:]
            rates = nil
            return
        }
        let elapsed = earlier.flatMap {
            $0.observer == traffic.observer ? traffic.date.timeIntervalSince($0.date) : nil
        }
        if elapsed == nil { baselines = [:] }

        var newRates: [Rate] = []
        var newBaselines: [ProcessIdentity: NetworkBytes] = [:]
        for (pid, counter) in traffic.counters {
            // The process number may have been reused since the observation.
            let current = running[pid].flatMap { $0.id.startedAt <= traffic.date ? $0 : nil }
            guard let process = current ?? lastKnown[pid] else { continue }
            newBaselines[process.id] = counter
            guard let elapsed, elapsed > 0 else { continue }
            let baseline = baselines[process.id] ?? .zero
            guard counter.received >= baseline.received, counter.sent >= baseline.sent else { continue }
            newRates.append(Rate(process: process, figures: NetworkFigures(
                down: Double(counter.received - baseline.received) / elapsed,
                up: Double(counter.sent - baseline.sent) / elapsed
            )))
        }
        baselines = newBaselines
        rates = elapsed == nil ? nil : newRates
    }
}
