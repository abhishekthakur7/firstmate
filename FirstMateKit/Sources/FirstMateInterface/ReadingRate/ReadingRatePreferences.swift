import FirstMateMonitoring
import FirstMateReadings
import Foundation
import Observation

/// The user's choice of how often readings are taken.
@Observable
public final class ReadingRatePreferences {
    private static let customKey = "customReadingRates"

    private let defaults: UserDefaults
    private let follow: (ReadingSchedule) -> Void

    var usesStandardSchedule: Bool {
        didSet {
            defaults.set(!usesStandardSchedule, forKey: Self.customKey)
            follow(schedule)
        }
    }

    /// Kept while the standard schedule is in use, so that switching it off brings back the user's rates.
    private var rates: [ReadingGroup: ReadingRate]

    /// - Parameter follow: Called with the new schedule whenever the user changes it.
    public init(defaults: UserDefaults = .standard, follow: @escaping (ReadingSchedule) -> Void) {
        self.defaults = defaults
        self.follow = follow
        usesStandardSchedule = !defaults.bool(forKey: Self.customKey)
        rates = Self.savedRates(in: defaults)
    }

    public static func savedSchedule(in defaults: UserDefaults = .standard) -> ReadingSchedule {
        defaults.bool(forKey: customKey) ? schedule(of: savedRates(in: defaults)) : .standard
    }

    func rate(of group: ReadingGroup) -> ReadingRate {
        rates[group] ?? Self.startingRate(of: group)
    }

    func read(_ group: ReadingGroup, at rate: ReadingRate) {
        rates[group] = rate
        defaults.set(rate.rawValue, forKey: Self.key(of: group))
        follow(schedule)
    }

    private var schedule: ReadingSchedule {
        usesStandardSchedule ? .standard : Self.schedule(of: rates)
    }

    private static func schedule(of rates: [ReadingGroup: ReadingRate]) -> ReadingSchedule {
        func interval(of group: ReadingGroup) -> Duration { (rates[group] ?? startingRate(of: group)).interval }
        return ReadingSchedule(
            activity: interval(of: .activity),
            sensors: interval(of: .sensors),
            projects: interval(of: .projects)
        )
    }

    /// The rate nearest the standard schedule that does not read more often than it.
    private static func startingRate(of group: ReadingGroup) -> ReadingRate {
        switch group {
        case .activity: .everyTwoSeconds
        case .sensors, .projects: .everyFiveSeconds
        }
    }

    private static func savedRates(in defaults: UserDefaults) -> [ReadingGroup: ReadingRate] {
        Dictionary(uniqueKeysWithValues: ReadingGroup.allCases.compactMap { group in
            ReadingRate(rawValue: defaults.integer(forKey: key(of: group))).map { (group, $0) }
        })
    }

    private static func key(of group: ReadingGroup) -> String { "readingRate.\(group.rawValue)" }
}
