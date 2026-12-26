import FirstMateReadings
import Foundation

extension MacDescription {
    public static func thisMac() -> MacDescription {
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let patch = system.patchVersion > 0 ? ".\(system.patchVersion)" : ""
        return MacDescription(
            model: DeviceTree.property("product-name", at: "IODeviceTree:/product")
                .map(String.init(nullTerminated:)),
            chipName: ProcessorDescription().chipName,
            memory: Double(ProcessInfo.processInfo.physicalMemory),
            systemVersion: "\(system.majorVersion).\(system.minorVersion)\(patch)"
        )
    }
}
