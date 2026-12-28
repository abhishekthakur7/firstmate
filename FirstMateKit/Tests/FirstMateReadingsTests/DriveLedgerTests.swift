import Foundation
import Testing
@testable import FirstMateReadings

struct DriveLedgerTests {
    @Test(arguments: [
        // The second drive was attached since.
        [1: .zero],
        // The second drive was reset since.
        [1: .zero, 2: DiskBytes(read: 10_000, written: 0)],
    ] as [[UInt64: DiskBytes]])
    func driveWithoutUsableEarlierCounterIsLeftOut(earlier: [UInt64: DiskBytes]) throws {
        var ledger = DriveLedger()
        let start = Date(timeIntervalSinceReferenceDate: 100)
        #expect(ledger.activity(of: earlier, at: start) == nil)
        let drives: [UInt64: DiskBytes] = [1: DiskBytes(read: 20, written: 0), 2: DiskBytes(read: 9_000, written: 0)]
        let later = ledger.activity(of: drives, at: start + 2)
        let activity = try #require(later)
        #expect(activity.rate.reading == 10)
        #expect(activity.moved.read == 20)
    }
}
