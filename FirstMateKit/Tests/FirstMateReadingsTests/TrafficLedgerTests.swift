import Foundation
import Testing
@testable import FirstMateReadings

struct TrafficLedgerTests {
    private let app = process(10, at: "/Applications/App.app/Contents/MacOS/App", coalition: 1)
    private let helper = process(11, at: "/opt/tool", responsible: 10, coalition: 1, startedAt: 101)
    private let idle = process(20, at: "/opt/idle", coalition: 2)

    @Test func movingAndIdleAppsAreBothMeasured() {
        var ledger = TrafficLedger()
        #expect(downloads(&ledger, [app, idle], traffic(at: 100, [10: 5_000]))["App"] == .some(nil))
        let speeds = downloads(&ledger, [app, idle], traffic(at: 102, [10: 9_000]))
        #expect(speeds == ["App": 2_000, "idle": 0])
    }

    @Test func endedProcessStillCountsTowardItsApp() {
        var ledger = TrafficLedger()
        _ = downloads(&ledger, [app], traffic(at: 100, [:]))
        _ = downloads(&ledger, [app, helper], traffic(at: 102, [11: 1_000]))
        #expect(downloads(&ledger, [app], traffic(at: 104, [11: 3_000]))["App"] == 1_000)
    }

    @Test func reusedProcessNumberIsNotBlamedForItsPredecessor() {
        let successor = process(10, at: "/opt/successor", startedAt: 103)
        var ledger = TrafficLedger()
        _ = downloads(&ledger, [app], traffic(at: 100, [10: 1_000]))
        #expect(downloads(&ledger, [successor], traffic(at: 102, [10: 5_000]))["successor"] == 0)
        #expect(downloads(&ledger, [successor], traffic(at: 104, [10: 200]))["successor"] == 100)
    }

    @Test func fallenCounterStartsNewBaseline() {
        var ledger = TrafficLedger()
        _ = downloads(&ledger, [app], traffic(at: 100, [10: 9_000]))
        #expect(downloads(&ledger, [app], traffic(at: 102, [10: 400]))["App"] == 0)
        #expect(downloads(&ledger, [app], traffic(at: 104, [10: 1_000]))["App"] == 300)
    }

    @Test func newOrLostObserverDropsOldBaselines() {
        var ledger = TrafficLedger()
        _ = downloads(&ledger, [app], traffic(at: 100, [10: 1_000]))
        #expect(downloads(&ledger, [app], traffic(at: 102, observer: 2, [10: 9_000]))["App"] == .some(nil))
        #expect(downloads(&ledger, [app], traffic(at: 104, observer: 2, [10: 9_400]))["App"] == 200)
        #expect(downloads(&ledger, [app], nil)["App"] == .some(nil))
    }

    private func traffic(at time: TimeInterval, observer: Int = 1, _ received: [Int32: UInt64]) -> ProcessTraffic {
        ProcessTraffic(
            observer: observer,
            date: Date(timeIntervalSinceReferenceDate: time),
            counters: received.mapValues { NetworkBytes(received: $0, sent: 0) }
        )
    }

    /// Download speeds by app name, `nil` for an app whose speed is not known.
    private func downloads(
        _ ledger: inout TrafficLedger,
        _ processes: [ProcessRecord],
        _ traffic: ProcessTraffic?
    ) -> [String: Double?] {
        let census = AppCensus(date: traffic?.date ?? .now, processes: processes)
        return Dictionary(uniqueKeysWithValues: ledger.usage(of: traffic, in: census).map {
            ($0.app.name, $0.total.value?.down)
        })
    }
}
