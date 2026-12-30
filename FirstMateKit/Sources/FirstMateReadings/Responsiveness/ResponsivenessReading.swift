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

    /// The processes to ask the window server about. Leaves out helpers and services, because asking about every
    /// process is slow, but not those of an app without a main program, which is judged by all of them.
    public static func candidates(in census: AppCensus) -> [ProcessRecord] {
        Set(census.processes.map(\.standaloneOwner)).flatMap { app in
            let target = ActionTarget(app: app, processes: census.processes(of: app))
            let isJudgedByAll = app != .macOS && !target.hasMainProgram
            return isJudgedByAll ? target.processes : target.processes.filter(mayShowWindows)
        }
    }

    private static func mayShowWindows(_ process: ProcessRecord) -> Bool {
        switch process.standaloneOwner {
        case .application(let bundlePath): process.isMainProgram(ofBundle: bundlePath)
        case .tool: true
        // The Finder, the Dock and the like.
        case .macOS:
            process.executablePath.hasPrefix("/System/Library/CoreServices/")
                && process.executablePath.contains(".app/Contents/MacOS/")
        }
    }

    /// An app is judged by the process that shows its windows, because it can carry on without a helper. macOS
    /// as a whole never counts as unresponsive.
    public func isUnresponsive(_ target: ActionTarget) -> Bool {
        guard !unresponsive.isEmpty, !target.isWholeApp || target.app != .macOS else { return false }
        let front = target.frontProcesses
        // A tool can show windows too, but has no bundle to tell its front process by. An iPad app's bundle keeps its
        // program elsewhere.
        return (front.isEmpty ? target.processes : front).contains { unresponsive.contains($0.id) }
    }
}
