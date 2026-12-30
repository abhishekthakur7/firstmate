import Foundation
import Testing
@testable import FirstMateReadings

struct UsageLedgerTests {
    private let start = ContinuousClock.now
    private let app = process(10, at: "/Applications/App.app/Contents/MacOS/App", coalition: 1)
    private let guest = process(12, at: "/Users/me/Guest.app/Contents/MacOS/Guest", responsible: 12, coalition: 1)

    @Test func fallenTotalStartsNewBaseline() {
        var ledger = UsageLedger<EnergyTotal>()
        // The outer `nil` means no usage at all, the inner one an app without a figure.
        func watts(at time: TimeInterval, joules: Double) -> Double?? {
            ledger.usage(
                processes: [:],
                coalitions: [
                    CoalitionID(1): CoalitionTotal(EnergyTotal(joules: joules, cpuTime: 0), activeTime: 1_000),
                ],
                in: census([app], at: time)
            ).map { $0.first?.total.value?.watts }
        }
        #expect(watts(at: 100, joules: 50) == .none)
        #expect(watts(at: 102, joules: 4) == .some(nil))
        #expect(watts(at: 104, joules: 10) == .some(3))
    }

    @Test func onlyNewCoalitionCountsFromZero() throws {
        let service = process(20, at: "/usr/libexec/service", coalition: 2, startedAt: 101)
        let fresh = process(30, at: "/opt/fresh", coalition: 3, startedAt: 101)
        var ledger = UsageLedger<DiskBytes>()
        _ = ledger.usage(processes: [:], coalitions: [:], in: census([app], at: 100))
        // Coalition 2 was active long before the last observation, as a restarted service's was; 3 was not.
        let later = ledger.usage(
            processes: [:],
            coalitions: [
                CoalitionID(2): CoalitionTotal(DiskBytes(read: 9_000, written: 0), activeTime: 600),
                CoalitionID(3): CoalitionTotal(DiskBytes(read: 40, written: 0), activeTime: 1),
            ],
            in: census([app, service, fresh], at: 102)
        )
        let usage = try #require(later)
        #expect(usage.first { $0.app == .macOS }?.total.value == nil)
        #expect(usage.first { $0.app.name == "fresh" }?.total.value?.reading == 20)
    }

    @Test func onlyFiguresThatRestOnEstimatesAreMarked() throws {
        let alone = try usage(by: [app])
        guard case .measured(let whole) = alone.total else { Issue.record("Expected a measured total"); return }
        #expect(whole.percent == 50)

        let shared = try usage(by: [app, guest])
        guard case .estimated(let part) = shared.total else { Issue.record("Expected an estimated total"); return }
        #expect(part.percent == 25)
    }

    /// The app's usage after two seconds in which its coalition worked for 1 s and each process for 0.5 s.
    private func usage(by processes: [ProcessRecord]) throws -> AppUsage<GPUFigures> {
        var ledger = UsageLedger<GPUTotal>()
        func observe(at time: TimeInterval, process: Double, coalition: Double) -> [AppUsage<GPUFigures>]? {
            ledger.usage(
                processes: processes.reduce(into: [:]) { $0[$1.id] = GPUTotal(gpuTime: process, cpuTime: nil) },
                coalitions: [
                    CoalitionID(1): CoalitionTotal(GPUTotal(gpuTime: coalition, cpuTime: 0), activeTime: 1_000),
                ],
                in: census(processes, at: time),
                processesAreEstimates: true
            )
        }
        _ = observe(at: 100, process: 0, coalition: 0)
        return try #require(observe(at: 102, process: 0.5, coalition: 1)?.first { $0.app.name == "App" })
    }

    private func census(_ processes: [ProcessRecord], at time: TimeInterval) -> AppCensus {
        AppCensus(
            date: Date(timeIntervalSinceReferenceDate: time),
            instant: start + .seconds(time),
            processes: processes
        )
    }
}
