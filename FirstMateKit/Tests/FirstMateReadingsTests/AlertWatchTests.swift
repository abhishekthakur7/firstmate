import Foundation
import Testing
@testable import FirstMateReadings

struct AlertWatchTests {
    private let editor = AppIdentity.application(bundlePath: "/Applications/Editor.app")
    private let gigabyte = 1_073_741_824.0

    @Test func busyAppIsReportedAgainOnlyAfterRecovering() {
        var watch = AlertWatch(rules: [AlertRule(.busyProcessor, limit: 100, window: 600)])
        #expect(run(&watch, minutes: 0..<9) { cpu($0, [editor: 150]) }.isEmpty)
        let alerts = run(&watch, minutes: 9..<30) { cpu($0, [editor: 150]) }
        #expect(alerts.map(\.cause) == [.busyProcessor(editor, percent: 150)])
        // Below the limit, but not by the fifth that counts as recovered.
        #expect(run(&watch, minutes: 30..<45) { cpu($0, [editor: 90]) }.isEmpty)
        #expect(run(&watch, minutes: 45..<60) { cpu($0, [editor: 150]) }.isEmpty)
        #expect(run(&watch, minutes: 60..<75) { cpu($0, [:]) }.isEmpty)
        #expect(run(&watch, minutes: 75..<90) { cpu($0, [editor: 150]) }.count == 1)
    }

    @Test func shortBurstIsNotReported() {
        var watch = AlertWatch(rules: [AlertRule(.busyProcessor, limit: 100, window: 600)])
        // Three minutes at 300% and seven at 5% still average under the limit.
        let alerts = run(&watch, minutes: 0..<40) { cpu($0, [editor: (20..<23).contains($0 / 60) ? 300 : 5]) }
        #expect(alerts.isEmpty)
    }

    @Test func macOSItselfIsNeverReported() {
        var watch = AlertWatch(rules: [AlertRule(.busyProcessor, limit: 100, window: 600)])
        #expect(run(&watch, minutes: 0..<40) { cpu($0, [.macOS: 400]) }.isEmpty)
    }

    @Test func growthCountsOnlyAfterAnAppHasSettled() {
        var watch = AlertWatch(rules: [AlertRule(.growingMemory, limit: gigabyte, window: 3600)])
        // The app opens after 20 minutes and takes 3 GB in its first two.
        #expect(run(&watch, minutes: 0..<120) { memory($0, $0 < 1200 ? 0 : min(3, ($0 - 1200) / 40)) }.isEmpty)
        let alerts = run(&watch, minutes: 120..<240) { memory($0, 3 + ($0 - 7200) / 3000) }
        #expect(alerts.count == 1)
        guard case .growingMemory(editor, let growth, let footprint) = alerts.first?.cause else {
            Issue.record("Expected growing memory"); return
        }
        #expect(growth >= gigabyte && growth < 1.1 * gigabyte)
        #expect(footprint >= 4 * gigabyte)
    }

    @Test func writingIsReportedAsSoonAsItAddsUp() {
        var watch = AlertWatch(rules: [AlertRule(.heavyWriting, limit: 10e9, window: 3600)])
        // At 20 MB a second, 10 GB is written in a little over 8 minutes. What is read does not count.
        let alerts = run(&watch, minutes: 0..<30) { time in
            let rate = DiskRate(reading: 500e6, writing: 20e6)
            return DiskReading(date: date(time), activity: nil, volumes: [], apps: [usage(editor, rate)])
        }
        #expect(alerts.count == 1)
        #expect(alerts.first.map { (8...10).contains(Int($0.date.timeIntervalSince(date(0)) / 60)) } == true)
    }

    @Test func pressureIsReportedAgainOnlyAfterStayingLow() {
        var watch = AlertWatch(rules: [AlertRule(.memoryPressure, limit: 1, window: 0)])
        func alerts(_ seconds: Range<Int>, _ pressure: MemoryPressure) -> [RaisedAlert] {
            stride(from: seconds.lowerBound, to: seconds.upperBound, by: 2)
                .flatMap { watch.observe(memory(Double($0), 4, pressure)) }
        }
        // Pressure has stayed low once it has been below the limit for a minute.
        #expect(alerts(0..<10, .high).map(\.cause) == [.memoryPressure(.high, holder: editor, footprint: 4 * gigabyte)])
        #expect(alerts(10..<40, .normal).isEmpty)
        #expect(alerts(40..<50, .high).isEmpty)
        #expect(alerts(50..<120, .normal).isEmpty)
        #expect(alerts(120..<130, .critical).count == 1)
    }

    @Test func risingPressureIsReportedAgain() {
        var watch = AlertWatch(rules: [AlertRule(.memoryPressure, limit: 1, window: 0)])
        let pressures: [MemoryPressure] = [.high, .critical, .high, .critical]
        let reported = pressures.enumerated().map { !watch.observe(memory(Double($0) * 2, 4, $1)).isEmpty }
        #expect(reported == [true, true, false, false])
    }

    @Test(arguments: [(600.0, 0), (86_400, 1), (-86_400, 1)])
    func onlyRecentPressureOfAnEarlierRunCountsAsReported(secondsSince: Double, expected: Int) {
        let rule = AlertRule(.memoryPressure, limit: 1, window: 0)
        var earlier = AlertWatch(rules: [rule])
        let logged = earlier.observe(memory(0, 4, .high))
        var watch = AlertWatch(rules: [rule])
        watch.resume(from: logged, at: date(secondsSince))
        #expect(watch.observe(memory(secondsSince, 4, .high)).count == expected)
    }

    @Test func problemThatOutlastsItsSnoozeIsReportedOnceMore() {
        var watch = AlertWatch(rules: [
            AlertRule(.busyProcessor, limit: 100, window: 600), AlertRule(.memoryPressure, limit: 1, window: 0),
        ])
        #expect(run(&watch, minutes: 0..<20) { cpu($0, [editor: 150]) }.count == 1)
        #expect(run(&watch, minutes: 0..<20) { memory($0, 4, .high) }.count == 1)
        watch.snooze(.busyProcessor, for: editor, until: date(1800))
        watch.snooze(.memoryPressure, for: editor, until: date(1800))
        #expect(run(&watch, minutes: 20..<30) { cpu($0, [editor: 150]) }.isEmpty)
        #expect(run(&watch, minutes: 20..<30) { memory($0, 4, .high) }.isEmpty)
        #expect(run(&watch, minutes: 30..<50) { cpu($0, [editor: 150]) }.count == 1)
        #expect(run(&watch, minutes: 30..<50) { memory($0, 4, .high) }.count == 1)
    }

    @Test func endOfSnoozeDoesNotRepeatPressureBlamedOnAnotherApp() {
        let browser = AppIdentity.application(bundlePath: "/Applications/Browser.app")
        var watch = AlertWatch(rules: [AlertRule(.memoryPressure, limit: 1, window: 0)])
        #expect(watch.observe(memory(0, 4, .high)).map(\.app) == [editor])
        watch.snooze(.memoryPressure, for: editor, until: date(60))
        #expect(watch.observe(memory(30, 4, .critical, of: browser)).map(\.app) == [browser])
        #expect(watch.observe(memory(60, 4, .critical, of: browser)).isEmpty)
    }

    @Test func changedWindowKeepsWhatWasReported() {
        var watch = AlertWatch(rules: [AlertRule(.busyProcessor, limit: 100, window: 1800)])
        #expect(run(&watch, minutes: 0..<40) { cpu($0, [editor: 150]) }.count == 1)
        watch.apply([AlertRule(.busyProcessor, limit: 100, window: 600)])
        #expect(run(&watch, minutes: 40..<60) { cpu($0, [editor: 150]) }.isEmpty)
    }

    @Test func longerWindowIsJudgedFromHistoryAtOnce() {
        var watch = AlertWatch(rules: [AlertRule(.busyProcessor, limit: 200, window: 600)])
        #expect(run(&watch, minutes: 0..<40) { cpu($0, [editor: 150]) }.isEmpty)
        watch.apply([AlertRule(.busyProcessor, limit: 100, window: 1800)])
        watch.refill(.busyProcessor, from: stride(from: 0, to: 2400, by: 2).map { cpu($0, [editor: 150]).sample })
        #expect(run(&watch, minutes: 40..<42) { cpu($0, [editor: 150]) }.count == 1)
    }

    @Test func whatAnEarlierRunReportedIsNotReportedAgain() throws {
        var watch = AlertWatch(rules: [AlertRule(.busyProcessor, limit: 100, window: 600)])
        let span = try #require(watch.spansToResume[.busyProcessor])
        // First Mate quit after 25 minutes and was opened again five minutes later.
        let saved = stride(from: 1800 - span, to: 1500, by: 2).map { cpu($0, [editor: 150]).sample }
        watch.resume(.busyProcessor, from: saved)
        #expect(run(&watch, minutes: 30..<50) { cpu($0, [editor: 150]) }.isEmpty)
    }

    @Test func ruleThatWasSwitchedOffStartsFromScratch() {
        let rule = AlertRule(.busyProcessor, limit: 100, window: 600)
        var switchedOff = rule
        switchedOff.isOn = false
        var watch = AlertWatch(rules: [rule])
        #expect(run(&watch, minutes: 0..<12) { cpu($0, [editor: 150]) }.count == 1)
        watch.apply([switchedOff])
        #expect(run(&watch, minutes: 12..<30) { cpu($0, [editor: 150]) }.isEmpty)
        watch.apply([rule])
        #expect(run(&watch, minutes: 30..<38) { cpu($0, [editor: 150]) }.isEmpty)
        #expect(run(&watch, minutes: 38..<45) { cpu($0, [editor: 150]) }.count == 1)
    }

    /// Takes a reading every two seconds. `reading` gets the time in seconds.
    private func run(
        _ watch: inout AlertWatch,
        minutes: Range<Int>,
        _ reading: (Double) -> some Reading
    ) -> [RaisedAlert] {
        stride(from: minutes.lowerBound * 60, to: minutes.upperBound * 60, by: 2)
            .flatMap { watch.observe(reading(Double($0))) }
    }

    private func date(_ time: Double) -> Date { Date(timeIntervalSinceReferenceDate: time) }

    private func usage<Figures>(_ app: AppIdentity, _ figures: Figures) -> AppUsage<Figures> {
        AppUsage(app: app, processes: [], total: .measured(figures))
    }

    private func cpu(_ time: Double, _ apps: [AppIdentity: Double]) -> CPUReading {
        CPUReading(
            date: date(time),
            chipName: "",
            load: CPULoad(user: 0, system: 0),
            loadAverage: LoadAverage(oneMinute: 0, fiveMinutes: 0, fifteenMinutes: 0),
            clusters: [],
            apps: apps.map { usage($0, CPUFigures(percent: $1, time: 0, threads: nil)) }
        )
    }

    private func memory(
        _ time: Double, _ gigabytes: Double, _ pressure: MemoryPressure = .normal, of app: AppIdentity? = nil
    ) -> MemoryReading {
        MemoryReading(
            date: date(time),
            composition: MemoryComposition(
                total: 16 * gigabyte, apps: 0, wired: 0, compressed: 0, cached: 0, free: 0
            ),
            pressure: pressure,
            swap: nil,
            apps: [usage(app ?? editor, MemoryFigures(footprint: gigabytes * gigabyte))]
        )
    }
}
