import FirstMateReadings
import Foundation

public actor EnergyProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private static let healthLifetime = Duration.seconds(3600)

    private let controller = SystemManagementController()
    private var ledger = UsageLedger<EnergyTotal>()
    private var health: BatteryHealth?
    private var healthExpiry = ContinuousClock.now

    public init() {}

    public func read(_ observation: ProcessObservation) async -> EnergyReading? {
        let census = observation.census
        let counters = await observation.counters
        guard let apps = ledger.usage(
            processes: counters.processes.mapValues { EnergyTotal(joules: $0.cpuJoules, cpuTime: $0.cpuTime) },
            coalitions: counters.coalitionTotals { EnergyTotal(joules: $0.joules, cpuTime: $0.cpuTime) },
            in: census,
            processesAreEstimates: true
        ) else { return nil }

        let supply = PowerSupply.now()
        if supply.battery != nil { refreshHealth() }
        return EnergyReading(
            date: census.date,
            powerDraw: controller?.positiveNumber(for: .systemPower),
            source: supply.source,
            battery: supply.battery.map { battery in
                BatteryState(
                    charge: battery.charge,
                    activity: battery.activity,
                    celsius: controller?.positiveNumber(for: .batteryTemperature),
                    health: health
                )
            },
            apps: apps,
            sleepAssertions: SleepAssertion.inEffect(onMains: supply.isMains),
            nappingProcesses: Set(census.processes.map(\.id).filter { AppNap.isActive(for: $0.pid) })
        )
    }

    /// Does not hold up the reading, so the first few may have no health yet.
    private func refreshHealth() {
        guard healthExpiry <= .now else { return }
        healthExpiry = .now + Self.healthLifetime
        Task { health = await BatteryHealthReport.current() ?? health }
    }
}
