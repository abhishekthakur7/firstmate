import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct InterfaceLedgerTests {
    @Test func speedUsesTheTimeThatPassed() {
        var ledger = InterfaceLedger()
        #expect(observe(&ledger, received: 1_000, at: 0) == nil)
        #expect(observe(&ledger, received: 7_000, at: 3) == 2_000)
        #expect(observe(&ledger, received: 8_000, at: 4) == 1_000)
    }

    @Test func aCounterThatStartsOverAfter4GiBKeepsCounting() {
        var ledger = InterfaceLedger()
        _ = observe(&ledger, received: (1 << 32) - 1_000, at: 0)
        #expect(observe(&ledger, received: 1_000, at: 1) == 2_000)
    }

    @Test func aResetInterfaceAddsNothing() {
        var ledger = InterfaceLedger()
        _ = observe(&ledger, received: 2_000_000_000, at: 0)
        #expect(observe(&ledger, received: 1_000, at: 1) == 0)
    }

    private func observe(_ ledger: inout InterfaceLedger, received: UInt64, at time: TimeInterval) -> Double? {
        ledger.activity(
            of: ["en0": NetworkBytes(received: received, sent: 0)],
            at: Date(timeIntervalSinceReferenceDate: time)
        )?.speed.down
    }
}
