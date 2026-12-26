import Foundation
import IOKit

/// The description of the Mac's hardware that the firmware hands to the kernel.
enum DeviceTree {
    static func property(_ name: String, at path: String) -> [UInt8]? {
        let entry = IORegistryEntryFromPath(kIOMainPortDefault, path)
        guard entry != 0 else { return nil }
        defer { IOObjectRelease(entry) }
        return (IORegistry.property(name, of: entry) as? Data).map(Array.init)
    }
}
