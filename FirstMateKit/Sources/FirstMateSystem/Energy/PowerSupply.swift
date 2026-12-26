import FirstMateReadings
import Foundation
import IOKit.ps

struct PowerSupply {
    struct Battery {
        let charge: Double
        let activity: BatteryState.Activity
    }

    let source: PowerSource?
    let battery: Battery?

    var isMains: Bool { if case .adapter = source { true } else { false } }

    static func now() -> PowerSupply {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue() else {
            return PowerSupply(source: nil, battery: nil)
        }
        return PowerSupply(
            source: source(providing: snapshot),
            battery: PowerSourceDescription.all(in: snapshot)
                .first { $0[kIOPSTypeKey] as? String == kIOPSInternalBatteryType }
                .flatMap(battery)
        )
    }

    private static func source(providing snapshot: CFTypeRef) -> PowerSource? {
        switch IOPSGetProvidingPowerSourceType(snapshot)?.takeUnretainedValue() as String? {
        case kIOPMBatteryPowerKey: return .battery
        case kIOPMUPSPowerKey: return .backupSupply
        case kIOPMACPowerKey:
            let adapter = IOPSCopyExternalPowerAdapterDetails()?.takeRetainedValue() as? [String: Any]
            return .adapter(watts: adapter?[kIOPSPowerAdapterWattsKey] as? Int)
        default: return nil
        }
    }

    private static func battery(from description: PowerSourceDescription) -> Battery? {
        guard let charge = description.charge else { return nil }
        let activity: BatteryState.Activity = if description[kIOPSPowerSourceStateKey] as? String == kIOPSBatteryPowerValue {
            .draining(timeLeft: duration(inMinutes: description[kIOPSTimeToEmptyKey]))
        } else if description[kIOPSIsChargingKey] as? Bool == true {
            .charging(timeToFull: duration(inMinutes: description[kIOPSTimeToFullChargeKey]))
        } else if description[kIOPSIsChargedKey] as? Bool == true {
            .full
        } else {
            .holding
        }
        return Battery(charge: charge, activity: activity)
    }

    /// -1 and 65535 both mean that macOS is still working out the time.
    private static func duration(inMinutes minutes: Any?) -> TimeInterval? {
        guard let minutes = minutes as? Int, minutes > 0, minutes < 65535 else { return nil }
        return TimeInterval(minutes) * 60
    }
}
