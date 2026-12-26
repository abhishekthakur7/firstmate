import FirstMateReadings
import Foundation

/// Each value has a key of its own, such as `alert.cpu.limit`, so a launch argument can replace it.
extension AlertRule {
    public static func saved(in defaults: UserDefaults = .standard) -> [AlertRule] {
        AlertKind.allCases.map { kind in
            var rule = standard(kind)
            if defaults.object(forKey: kind.key("on")) != nil { rule.isOn = defaults.bool(forKey: kind.key("on")) }
            let limit = defaults.double(forKey: kind.key("limit"))
            if limit > 0 { rule.limit = limit }
            let window = defaults.double(forKey: kind.key("window"))
            if window > 0 { rule.window = window }
            return rule
        }
    }

    func save(in defaults: UserDefaults, replacing old: AlertRule) {
        if isOn != old.isOn { defaults.set(isOn, forKey: kind.key("on")) }
        if limit != old.limit { defaults.set(limit, forKey: kind.key("limit")) }
        if window != old.window { defaults.set(window, forKey: kind.key("window")) }
    }
}

extension AlertKind {
    fileprivate func key(_ value: String) -> String { "alert.\(rawValue).\(value)" }
}
