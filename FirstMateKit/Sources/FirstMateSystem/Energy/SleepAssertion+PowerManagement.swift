import FirstMateReadings
import Foundation
import IOKit.pwr_mgt

extension SleepAssertion {
    /// Includes the older names of the first two, which many apps still use and macOS reports unchanged.
    private static let types: Set = [
        kIOPMAssertPreventUserIdleSystemSleep, kIOPMAssertPreventUserIdleDisplaySleep,
        kIOPMAssertionTypeNoIdleSleep, kIOPMAssertionTypeNoDisplaySleep,
        kIOPMAssertNetworkClientActive,
    ]
    /// macOS ignores it on battery power.
    private static let typeOnMains = kIOPMAssertionTypePreventSystemSleep

    /// Longest held first.
    static func inEffect(onMains isOnMains: Bool) -> [SleepAssertion] {
        var answer: Unmanaged<CFDictionary>?
        guard
            IOPMCopyAssertionsByProcess(&answer) == kIOReturnSuccess,
            let holders = answer?.takeRetainedValue() as? [Int32: [[String: Any]]]
        else { return [] }
        return holders
            .flatMap { holder, entries in entries.map { (holder: holder, entry: $0) } }
            .filter { preventsSleep($0.entry, onMains: isOnMains) && !followsDisplay($0.entry) }
            .sorted { start(of: $0.entry) < start(of: $1.entry) }
            .map { holder, entry in
                SleepAssertion(
                    holder: holder,
                    beneficiary: entry["AssertionOnBehalfOfPID"] as? Int32,
                    reason: reason(for: entry)
                )
            }
    }

    private static func preventsSleep(_ entry: [String: Any], onMains isOnMains: Bool) -> Bool {
        guard
            let type = entry[kIOPMAssertionTypeKey] as? String,
            let level = entry[kIOPMAssertionLevelKey] as? Int, level != kIOPMAssertionLevelOff
        else { return false }
        return types.contains(type) || (isOnMains && type == typeOnMains)
    }

    /// The power service holds an assertion of its own whenever the display is on. It is no cause of anything.
    private static func followsDisplay(_ entry: [String: Any]) -> Bool {
        entry["Process Name"] as? String == "powerd" && entry["AssertionOnBehalfOfPID"] == nil
    }

    private static func start(of entry: [String: Any]) -> Date {
        entry["AssertStartWhen"] as? Date ?? .distantPast
    }

    /// The sound service names its assertions after devices, but lists what they are for.
    private static func reason(for entry: [String: Any]) -> SleepReason? {
        let resources = entry["ResourcesUsed"] as? [String] ?? []
        if resources.contains("audio-in") { return .usingMicrophone }
        if resources.contains("audio-out") { return .playingSound }
        return (entry[kIOPMAssertionNameKey] as? String).flatMap { SleepReason(stated: $0) }
    }
}
