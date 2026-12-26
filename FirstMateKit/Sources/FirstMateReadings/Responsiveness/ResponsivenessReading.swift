import Foundation

/// Which processes macOS considers to have stopped responding. Has no figures of its own.
public struct ResponsivenessReading: Reading {
    public static let id = ReadingID("responsiveness")

    public let date: Date
    private let unresponsive: Set<ProcessIdentity>

    public var series: [SeriesID: Double] { [:] }
    public var figuresByApp: [AppIdentity: Double] { [:] }

    public init(date: Date, unresponsive: Set<ProcessIdentity>) {
        self.date = date
        self.unresponsive = unresponsive
    }

    /// An app is judged by the process that shows its windows, because it can carry on without a helper. macOS
    /// as a whole never counts as unresponsive.
    public func isUnresponsive(_ target: ActionTarget) -> Bool {
        guard !unresponsive.isEmpty, !target.isWholeApp || target.app != .macOS else { return false }
        let front = target.frontProcesses
        // A tool can show windows too, but has no bundle to tell its front process by.
        return (front.isEmpty ? target.processes : front).contains { unresponsive.contains($0.id) }
    }
}
