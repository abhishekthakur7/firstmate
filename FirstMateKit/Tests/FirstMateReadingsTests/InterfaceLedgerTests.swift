import Foundation
import Testing
@testable import FirstMateReadings

struct InterfaceLedgerTests {
    @Test func speedUsesTheTimeThatPassed() {
        var ledger = InterfaceLedger()
        #expect(observe(&ledger, received: 1_000, at: 0) == nil)
        #expect(observe(&ledger, received: 7_000, at: 3) == 2_000)
        #expect(observe(&ledger, received: 8_000, at: 4) == 1_000)
    }

    @Test(arguments: [
        // Wrapped at 4 GiB, with 1,000 bytes moved on each side.
        ((1 << 32) - 1_000, 2_000),
        // A wrap would mean over 2 GiB, so the interface was reset.
        (2_000_000_000, 0),
    ] as [(UInt64, Double)])
    func fallenCounterCountsOnlyAPlausibleWrap(earlier: UInt64, expected: Double) {
        var ledger = InterfaceLedger()
        _ = observe(&ledger, received: earlier, at: 0)
        #expect(observe(&ledger, received: 1_000, at: 1) == expected)
    }

    private func observe(_ ledger: inout InterfaceLedger, received: UInt64, at time: TimeInterval) -> Double? {
        ledger.activity(
            of: ["en0": NetworkBytes(received: received, sent: 0)],
            at: Date(timeIntervalSinceReferenceDate: time)
        )?.speed.down
    }
}
