import Foundation

public struct ServerActivityWatch: Sendable {
    private struct Observation {
        let watchedSince: Date
        var lastObserved: Date
        var times: [ProcessIdentity: TimeInterval]
        var lastWork: Date?
    }

    /// Percent of one core. An idle server still wakes up for timers and to watch files.
    private static let workingPercent = 0.5
    /// Long enough that a server is not called idle while someone reads a page between two reloads.
    private static let idleDelay: TimeInterval = 600

    private var observations: [ProcessIdentity: Observation] = [:]

    public init() {}

    /// - Parameter times: The CPU time used so far by each process of each server.
    public mutating func observe(_ times: [ProcessIdentity: [ProcessIdentity: TimeInterval]], at date: Date) {
        observations = observations.filter { times[$0.key] != nil }
        for (server, processes) in times {
            guard var observation = observations[server] else {
                observations[server] = Observation(watchedSince: date, lastObserved: date, times: processes)
                continue
            }
            let elapsed = date.timeIntervalSince(observation.lastObserved)
            guard elapsed > 0 else { continue }
            let used = processes.reduce(0) { $0 + max(0, $1.value - observation.times[$1.key, default: 0]) }
            if used / elapsed * 100 >= Self.workingPercent { observation.lastWork = date }
            observation.lastObserved = date
            observation.times = processes
            observations[server] = observation
        }
    }

    /// Returns `nil` until the server has been watched for long enough to tell.
    public func activity(of server: ProcessIdentity) -> ServerActivity? {
        guard let observation = observations[server] else { return nil }
        let quietSince = observation.lastWork ?? observation.watchedSince
        if observation.lastObserved.timeIntervalSince(quietSince) >= Self.idleDelay {
            return .idle(since: quietSince, isExact: observation.lastWork != nil)
        }
        return observation.lastWork == nil ? nil : .working
    }
}
