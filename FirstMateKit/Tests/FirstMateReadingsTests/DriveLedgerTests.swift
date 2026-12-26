import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct DriveLedgerTests {
    @Test func aDriveJustAttachedDoesNotAddItsPast() throws {
        var ledger = DriveLedger()
        let start = Date(timeIntervalSinceReferenceDate: 100)
        #expect(ledger.activity(of: [1: .zero], at: start) == nil)
        let drives: [UInt64: DiskBytes] = [1: DiskBytes(read: 20, written: 0), 2: DiskBytes(read: 9_000, written: 0)]
        let later = ledger.activity(of: drives, at: start + 2)
        let activity = try #require(later)
        #expect(activity.rate.reading == 10)
        #expect(activity.moved.read == 20)
    }
}
