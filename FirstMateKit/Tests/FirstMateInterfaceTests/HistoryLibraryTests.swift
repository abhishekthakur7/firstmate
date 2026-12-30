import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateInterface

struct HistoryLibraryTests {
    @Test func oneFailedReadLeavesNoPeriodLookingEmpty() async throws {
        let defaults = try #require(UserDefaults(suiteName: "HistoryLibraryTests-\(UUID())"))
        let history = HistoryLibrary(archive: ReplacedArchive(), defaults: defaults)
        let summaries = await history.summaries(of: CPUReading.id, over: [.today, .lastDay], at: .now)
        #expect(summaries.mapValues(\.coverage) == [.today: .unreadable, .lastDay: .unreadable])
    }
}

/// Fails to read once, then has an empty file in place of the damaged one.
private actor ReplacedArchive: HistoryArchive {
    nonisolated let folder = URL.temporaryDirectory
    private var isDamaged = true

    func samples(of reading: ReadingID, since date: Date) -> HistoryExcerpt {
        defer { isDamaged = false }
        return isDamaged ? .unreadable(stillInMemory: []) : .read([])
    }

    func record(_ sample: ReadingSample) {}
    func setRetention(_ retention: HistoryRetention) {}
    func clear() {}
    func bytesUsed() -> Int { 0 }
}
