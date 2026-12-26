import Foundation

public struct EnergyVerdict: Equatable, Sendable {
    public enum Situation: Equatable, Sendable {
        case onBattery(timeLeft: TimeInterval?)
        case runningLow(timeLeft: TimeInterval?)
        case charging(timeToFull: TimeInterval?)
        case full
        case holding(charge: Double)
        case withoutBattery

        public var isProblem: Bool { if case .runningLow = self { true } else { false } }
    }

    public struct Leader: Equatable, Sendable {
        public let app: AppIdentity
        /// Share of the power all apps use together, from 0 to 1.
        public let share: Double
    }

    public let situation: Situation
    public let leader: Leader?

    private static let lowCharge = 20.0
    private static let notableWatts = 2.0
    private static let notableShare = 0.25

    public init(battery: BatteryState?, recent samples: [ReadingSample]) {
        situation = Self.situation(of: battery)
        leader = Self.leader(in: AppRanking(of: samples.latestHalfMinute()))
    }

    private static func situation(of battery: BatteryState?) -> Situation {
        guard let battery else { return .withoutBattery }
        return switch battery.activity {
        case .draining(let time) where battery.charge <= lowCharge: .runningLow(timeLeft: time)
        case .draining(let time): .onBattery(timeLeft: time)
        case .charging(let time): .charging(timeToFull: time)
        case .full: .full
        case .holding: .holding(charge: battery.charge)
        }
    }

    private static func leader(in ranking: AppRanking) -> Leader? {
        let total = ranking.entries.reduce(0) { $0 + $1.average }
        guard
            let first = ranking.leader,
            first.average >= notableWatts, first.average / total >= notableShare
        else { return nil }
        return Leader(app: first.app, share: first.average / total)
    }
}
