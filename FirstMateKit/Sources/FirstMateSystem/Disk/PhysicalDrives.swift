import FirstMateReadings
import Foundation
import IOKit

enum PhysicalDrives {
    /// Bytes moved since each drive was attached, by the ID of its registry entry.
    static func counters() -> [UInt64: DiskBytes] {
        var iterator: io_iterator_t = 0
        guard
            IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOBlockStorageDriver"), &iterator)
                == KERN_SUCCESS
        else { return [:] }

        var counters: [UInt64: DiskBytes] = [:]
        IORegistry.forEachEntry(in: iterator) { driver in
            var id: UInt64 = 0
            guard
                !isDiskImage(driver),
                IORegistryEntryGetRegistryEntryID(driver, &id) == KERN_SUCCESS,
                let statistics = IORegistry.property("Statistics", of: driver) as? [String: Any],
                let read = statistics["Bytes (Read)"] as? UInt64,
                let written = statistics["Bytes (Write)"] as? UInt64
            else { return }
            counters[id] = DiskBytes(read: read, written: written)
        }
        return counters
    }

    /// An open disk image looks like a drive, but its bytes already count for the drive it is stored on.
    private static func isDiskImage(_ driver: io_service_t) -> Bool {
        let protocolCharacteristics = IORegistryEntrySearchCFProperty(
            driver,
            kIOServicePlane,
            "Protocol Characteristics" as CFString,
            nil,
            IOOptionBits(kIORegistryIterateRecursively | kIORegistryIterateParents)
        ) as? [String: Any]
        return protocolCharacteristics?["Physical Interconnect"] as? String == "Virtual Interface"
    }
}
