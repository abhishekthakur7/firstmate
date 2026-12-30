import Foundation

public struct RaisedAlert: Sendable, Codable, Identifiable {
    public enum Cause: Sendable, Codable, Equatable {
        case busyProcessor(AppIdentity, percent: Double)
        case growingMemory(AppIdentity, growth: Double, footprint: Double)
        /// `holder` is set only when one app holds enough memory for closing it to help.
        case memoryPressure(MemoryPressure, holder: AppIdentity?, footprint: Double)
        case heavyWriting(AppIdentity, bytes: Double)
        case heavyTraffic(AppIdentity, bytes: Double)
        /// Bytes on the startup disk.
        case lowDiskSpace(free: Double, total: Double)
    }

    public let id: UUID
    public let date: Date
    public let cause: Cause
    /// The rule's limit and window when the alert was raised. The user may have changed them since.
    public let limit: Double
    public let window: TimeInterval

    init(_ cause: Cause, under rule: AlertRule, at date: Date) {
        id = UUID()
        self.date = date
        self.cause = cause
        limit = rule.limit
        window = rule.window
    }

    public var kind: AlertKind {
        switch cause {
        case .busyProcessor: .busyProcessor
        case .growingMemory: .growingMemory
        case .memoryPressure: .memoryPressure
        case .heavyWriting: .heavyWriting
        case .heavyTraffic: .heavyTraffic
        case .lowDiskSpace: .lowDiskSpace
        }
    }

    public var app: AppIdentity? {
        switch cause {
        case .busyProcessor(let app, _), .growingMemory(let app, _, _),
             .heavyWriting(let app, _), .heavyTraffic(let app, _): app
        case .memoryPressure(_, let holder, _): holder
        case .lowDiskSpace: nil
        }
    }
}
