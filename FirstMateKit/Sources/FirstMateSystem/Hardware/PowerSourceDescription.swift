import Foundation
import IOKit.ps

/// What macOS says about one battery, whether the Mac's own or an accessory's.
struct PowerSourceDescription {
    private let properties: [String: Any]

    static func all(in snapshot: CFTypeRef) -> [PowerSourceDescription] {
        let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef] ?? []
        return sources
            .compactMap { IOPSGetPowerSourceDescription(snapshot, $0)?.takeUnretainedValue() as? [String: Any] }
            .map(PowerSourceDescription.init)
    }

    subscript(key: String) -> Any? { properties[key] }

    /// Percent of the maximum capacity.
    var charge: Double? {
        guard
            let current = properties[kIOPSCurrentCapacityKey] as? Double,
            let maximum = properties[kIOPSMaxCapacityKey] as? Double, maximum > 0
        else { return nil }
        return current / maximum * 100
    }
}
