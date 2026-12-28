import Foundation
import Testing
@testable import FirstMateReadings

struct ServerActivityWatchTests {
    private static let server = ProcessIdentity(pid: 10, startedAt: .distantPast)
    private static let start = Date(timeIntervalSinceReferenceDate: 0)

    /// Too little processor time to count as work. Sixty of these observations are the ten minutes of idleness.
    private static func quiet(_ observations: Int) -> [TimeInterval] {
        Array(repeating: 0.01, count: observations)
    }

    /// Observes every ten seconds. Each entry is the processor time used since the observation before.
    private func activity(after work: [TimeInterval]) -> ServerActivity? {
        var watch = ServerActivityWatch()
        var total: TimeInterval = 50
        watch.observe([Self.server: [Self.server: total]], at: Self.start)
        for (index, seconds) in work.enumerated() {
            total += seconds
            watch.observe([Self.server: [Self.server: total]], at: Self.start + Double(index + 1) * 10)
        }
        return watch.activity(of: Self.server)
    }

    @Test(arguments: [
        (quiet(59), nil),
        (quiet(60), .idle(since: start, isExact: false)),
        ([0.01, 0.5, 0.01], .working),
        ([0.5] + quiet(60), .idle(since: start + 10, isExact: true)),
    ] as [([TimeInterval], ServerActivity?)])
    func serverIsIdleOnlyAfterTenQuietMinutes(work: [TimeInterval], expected: ServerActivity?) {
        #expect(activity(after: work) == expected)
    }
}
