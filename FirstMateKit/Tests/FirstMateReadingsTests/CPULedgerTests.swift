import Foundation
import Testing
@testable import FirstMateReadings

struct CPULedgerTests {
    private let app = process(10, at: "/Applications/App.app/Contents/MacOS/App", coalition: 1)
    private let child = process(11, at: "/opt/tool", parent: 10, responsible: 10, coalition: 1)

    @Test func appAloneInItsCoalitionGetsCoalitionFigures() throws {
        let usage = try usage(
            from: [app: (0, 0)], coalitions: [1: 0],
            to: [app: (1, 0)], coalitions: [1: 3]
        )
        #expect(usage["App"]?.measuredPercent == 150)
    }

    @Test func appsSharingCoalitionGetOnlyTheirOwnProcesses() throws {
        let guest = process(12, at: "/Users/me/Guest.app/Contents/MacOS/Guest", responsible: 12, coalition: 1)
        let usage = try usage(
            from: [app: (0, 0), guest: (0, 0)], coalitions: [1: 0],
            to: [app: (1, 0), guest: (0.5, 0)], coalitions: [1: 2]
        )
        #expect(usage["App"]?.measuredPercent == 50)
        #expect(usage["Guest"]?.measuredPercent == 25)
    }

    @Test func endedChildWorkIsCountedOnceWithoutCoalitions() throws {
        // The child had used 3 s when last seen and 4 s when it ended, so 1 s is new.
        let usage = try usage(from: [app: (0, 0), child: (3, 0)], to: [app: (0, 4)])
        #expect(usage["App"]?.measuredPercent == 50)
    }

    @Test func reusedProcessNumberStartsFromZero() throws {
        let successor = process(10, at: app.executablePath, startedAt: 101)
        let usage = try usage(from: [app: (50, 0)], to: [successor: (1, 0)])
        #expect(usage["App"]?.measuredPercent == 50)
    }

    @Test func missingFiguresAreNotZero() throws {
        let hidden = process(20, at: "/opt/daemon")
        let usage = try usage(from: [:], to: [:], unreadable: [hidden])
        #expect(usage["daemon"]?.total.value == nil)
    }

    /// Two observations, two seconds apart. Times are pairs of own and ended children's seconds.
    private func usage(
        from earlier: [ProcessRecord: (TimeInterval, TimeInterval)],
        coalitions earlierCoalitions: [UInt64: TimeInterval] = [:],
        to later: [ProcessRecord: (TimeInterval, TimeInterval)],
        coalitions laterCoalitions: [UInt64: TimeInterval] = [:],
        unreadable: [ProcessRecord] = []
    ) throws -> [String: AppUsage<CPUFigures>] {
        var ledger = CPULedger()
        let start = ContinuousClock.now
        func observe(
            _ times: [ProcessRecord: (TimeInterval, TimeInterval)],
            _ coalitions: [UInt64: TimeInterval],
            at time: TimeInterval
        ) -> [AppUsage<CPUFigures>]? {
            let census = AppCensus(
                date: Date(timeIntervalSinceReferenceDate: time),
                instant: start + .seconds(time),
                processes: Array(times.keys) + unreadable
            )
            let counters = CPUCounters(
                processes: Dictionary(uniqueKeysWithValues: times.map {
                    ($0.id, CPUCounters.Process(time: $1.0, endedChildrenTime: $1.1, threads: 1))
                }),
                coalitions: Dictionary(uniqueKeysWithValues: coalitions.map {
                    (CoalitionID($0), CoalitionTotal($1, activeTime: 1_000))
                })
            )
            return ledger.usage(of: counters, in: census)
        }
        #expect(observe(earlier, earlierCoalitions, at: 100) == nil)
        let usage = try #require(observe(later, laterCoalitions, at: 102))
        return Dictionary(uniqueKeysWithValues: usage.map { ($0.app.name, $0) })
    }
}

extension AppUsage<CPUFigures> {
    fileprivate var measuredPercent: Double? {
        guard case .measured(let figures) = total else { return nil }
        return figures.percent
    }
}

extension ProcessRecord: Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
