import Foundation

public struct AlertRule: Sendable, Equatable {
    public let kind: AlertKind
    public var isOn: Bool
    /// Percent of one core, bytes, or the raw value of a `MemoryPressure`, depending on the kind.
    public var limit: Double
    /// Unused for memory pressure, which is judged on every reading.
    public var window: TimeInterval

    public init(_ kind: AlertKind, isOn: Bool = true, limit: Double, window: TimeInterval) {
        self.kind = kind
        self.isOn = isOn
        self.limit = limit
        self.window = window
    }

    public static func standard(_ kind: AlertKind) -> AlertRule {
        switch kind {
        // A program stuck on one core stays just short of 100.
        case .busyProcessor: AlertRule(kind, limit: 90, window: 600)
        case .growingMemory: AlertRule(kind, limit: 1_073_741_824, window: 3600)
        case .memoryPressure: AlertRule(kind, limit: Double(MemoryPressure.high.rawValue), window: 0)
        case .heavyWriting: AlertRule(kind, limit: 20e9, window: 3600)
        case .heavyTraffic: AlertRule(kind, isOn: false, limit: 5e9, window: 3600)
        }
    }
}
