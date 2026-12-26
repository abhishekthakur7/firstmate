import AppKit
import Darwin
import FirstMateReadings

public struct SystemProcessControl: ProcessControl {
    public init() {}

    public func state(of process: ProcessIdentity) -> ProcessState {
        guard let entry = kinfo_proc(ofProcess: process.pid), entry.identity == process else { return .ended }
        return switch Int32(entry.kp_proc.p_stat) {
        case SZOMB: .ended
        case SSTOP: .paused
        default: .running
        }
    }

    public func send(_ signal: ProcessSignal, to process: ProcessIdentity) -> SignalDelivery {
        // The pid may belong to another process by now.
        guard process.pid > 1, state(of: process) != .ended else { return .ended }
        let number = switch signal {
        case .terminate: SIGTERM
        case .kill: SIGKILL
        case .pause: SIGSTOP
        case .resume: SIGCONT
        }
        if kill(process.pid, number) == 0 { return .delivered }
        return errno == ESRCH ? .ended : .notPermitted
    }

    public func askToQuit(_ process: ProcessIdentity) -> Bool {
        guard
            state(of: process) != .ended,
            let app = NSRunningApplication(processIdentifier: process.pid),
            app.activationPolicy != .prohibited
        else { return false }
        return app.terminate()
    }

    public func openApp(at bundlePath: String) async -> Bool {
        let url = URL(filePath: bundlePath, directoryHint: .isDirectory)
        return (try? await NSWorkspace.shared.openApplication(at: url, configuration: .init())) != nil
    }
}
