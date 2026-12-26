import FirstMateReadings
import Foundation
import IOKit.ps

/// Wireless accessories from the list behind the system's battery menu, which can be read without the
/// permission that Bluetooth requires.
struct AccessoryBatteries {
    private typealias CopyPowerSources = @convention(c) (Int32) -> Unmanaged<CFTypeRef>?

    private static let accessorySources: Int32 = 4

    private let copyPowerSources: CopyPowerSources? = PrivateFunction.named("IOPSCopyPowerSourcesByType")

    func read() -> [AccessoryBattery] {
        guard let snapshot = copyPowerSources?(Self.accessorySources)?.takeRetainedValue() else { return [] }
        return PowerSourceDescription.all(in: snapshot)
            .compactMap(battery)
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func battery(from description: PowerSourceDescription) -> AccessoryBattery? {
        guard
            let id = description[kIOPSPowerSourceIDKey] as? Int,
            let name = description[kIOPSNameKey] as? String,
            let charge = description.charge
        else { return nil }
        return AccessoryBattery(
            id: id,
            name: name,
            kind: kind(of: description["Accessory Category"] as? String),
            charge: charge
        )
    }

    private func kind(of category: String?) -> AccessoryBattery.Kind {
        switch category {
        case "Mouse": .mouse
        case "Keyboard": .keyboard
        case "Trackpad": .trackpad
        case "Headphone", "Headphones", "Headset": .headphones
        default: .other
        }
    }
}
