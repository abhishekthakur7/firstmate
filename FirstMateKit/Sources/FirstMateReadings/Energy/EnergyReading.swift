import Foundation

public struct EnergyReading: Reading {
    public static let id = ReadingID("energy")

    public let date: Date
    /// Watts drawn by the whole Mac. Apps account for only part of it, because the display, memory and radios
    /// are not counted toward any of them.
    public let powerDraw: Double?
    public let source: PowerSource?
    /// `nil` on Macs without a battery.
    public let battery: BatteryState?
    /// Largest first. Always estimates, because macOS models energy instead of metering it.
    public let apps: [AppUsage<EnergyFigures>]
    public let sleepBlockers: [SleepBlocker]
    private let nappingProcesses: Set<ProcessIdentity>

    public var series: [SeriesID: Double] {
        var series: [SeriesID: Double] = [:]
        series[.powerDraw] = powerDraw
        series[.batteryLevel] = battery?.charge
        return series
    }

    public var figuresByApp: [AppIdentity: Double] { apps.figuresByApp(\.watts) }

    /// - Parameters:
    ///   - sleepAssertions: Those in effect, longest held first.
    ///   - nappingProcesses: Leaves out processes that macOS does not answer for.
    public init(
        date: Date,
        powerDraw: Double?,
        source: PowerSource?,
        battery: BatteryState?,
        apps: [AppUsage<EnergyFigures>],
        sleepAssertions: [SleepAssertion],
        nappingProcesses: Set<ProcessIdentity>
    ) {
        self.date = date
        self.powerDraw = powerDraw
        self.source = source
        self.battery = battery
        self.apps = apps.map(Self.markingAsEstimate).ranked(by: \.watts)
        sleepBlockers = SleepBlocker.all(behind: sleepAssertions, among: apps)
        self.nappingProcesses = nappingProcesses
    }

    /// An app naps when its main program does. Its helpers often nap on their own while it is in use, as those of
    /// a browser's background tabs do.
    public func state(of target: ActionTarget) -> EnergyState? {
        let preventsSleep = sleepBlockers.contains { blocker in
            blocker.app == target.app
                && (target.isWholeApp || target.processes.contains { blocker.processes.contains($0.id) })
        }
        if preventsSleep { return .preventingSleep }
        let front = target.frontProcesses
        return !front.isEmpty && front.allSatisfy { nappingProcesses.contains($0.id) } ? .napping : nil
    }

    private static func markingAsEstimate(_ usage: AppUsage<EnergyFigures>) -> AppUsage<EnergyFigures> {
        AppUsage(
            app: usage.app,
            processes: usage.processes.map { ProcessUsage(process: $0.process, figures: $0.figures.asEstimate) },
            total: usage.total.asEstimate
        )
    }
}

extension MeasuredValue {
    fileprivate var asEstimate: Self {
        if case .measured(let value) = self { .estimated(value) } else { self }
    }
}

extension SeriesID {
    public static let powerDraw = SeriesID("energy.power")
    public static let batteryLevel = SeriesID("energy.battery")
}
