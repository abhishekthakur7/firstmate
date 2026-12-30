import Foundation
import Synchronization
import Testing
@testable import FirstMateSystem

struct LastKnownTests {
    @Test func waitsForTheAnswerOfTheLookupItStarts() async {
        let latest = LastKnown<Int>(patience: .seconds(5))
        #expect(await latest.current { ($0 ?? 0) + 1 } == 1)
        #expect(await latest.current { ($0 ?? 0) + 1 } == 2)
    }

    @Test func hungLookupLeavesTheLastAnswerAndStartsNoOther() async {
        let drive = HungDrive()
        let latest = LastKnown<Int>(patience: .milliseconds(20))
        while await latest.current({ _ in 1 }) == nil {}
        // Each number stands for what was running when the question was put.
        for question in 2...4 { #expect(await latest.current { _ in drive.answer(question) } == 1) }
        #expect(drive.lookups == 1)
        drive.reconnect()
        while await latest.current({ _ in 5 }) != 5 {}
    }

    @Test func hasNoAnswerWhileTheFirstLookupHangs() async {
        let drive = HungDrive()
        let latest = LastKnown<Int>(patience: .milliseconds(20))
        for _ in 0..<3 { #expect(await latest.current { _ in drive.answer(1) } == nil) }
        #expect(drive.lookups == 1)
        drive.reconnect()
        while await latest.current({ _ in 2 }) != 2 {}
    }
}

/// Hangs every lookup until reconnected.
private final class HungDrive: Sendable {
    private let started = Mutex(0)
    private let reconnected = DispatchSemaphore(value: 0)

    var lookups: Int { started.withLock { $0 } }

    func answer(_ answer: Int) -> Int {
        started.withLock { $0 += 1 }
        // Gives up in the end, so that a caller stuck on the drive fails the test instead of hanging it. That is
        // far longer than a busy machine holds a test up, which on a shared runner has been over a second.
        _ = reconnected.wait(timeout: .now() + 30)
        return answer
    }

    func reconnect() {
        reconnected.signal()
    }
}
