import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct ServerActivityWatchTests {
    private let server = ProcessIdentity(pid: 10, startedAt: .distantPast)
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    /// Observes every ten seconds. Each entry is the processor time used since the observation before.
    private func activity(after work: [TimeInterval]) -> ServerActivity? {
        var watch = ServerActivityWatch()
        var total: TimeInterval = 50
        watch.observe([server: [server: total]], at: start)
        for (index, seconds) in work.enumerated() {
            total += seconds
            watch.observe([server: [server: total]], at: start + Double(index + 1) * 10)
        }
        return watch.activity(of: server)
    }

    @Test func aQuietServerIsIdleOnlyOnceItHasBeenWatchedLongEnough() {
        #expect(activity(after: Array(repeating: 0.01, count: 59)) == nil)
        #expect(activity(after: Array(repeating: 0.01, count: 60)) == .idle(since: start, isExact: false))
    }

    @Test func workKeepsAServerFromBeingIdleForAWhile() {
        #expect(activity(after: [0.01, 0.5, 0.01]) == .working)
        #expect(activity(after: [0.5] + Array(repeating: 0.01, count: 60)) == .idle(since: start + 10, isExact: true))
    }
}
