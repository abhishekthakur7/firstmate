/// Which actions First Mate itself allows, whatever macOS would permit.
public struct ActionRules: Sendable {
    public enum Refusal: Hashable, Sendable {
        case partOfMacOS
        case isFirstMate
        case hostsFirstMate
        case onlyAppsRestart
    }

    /// System programs whose end would close the session or freeze the screen.
    private static let essentialPrograms: Set<String> = [
        "launchd", "kernel_task", "WindowServer", "loginwindow", "Dock", "Finder", "SystemUIServer",
        "ControlCenter", "WindowManager", "logd", "opendirectoryd", "securityd", "coreservicesd",
        "launchservicesd", "tccd", "cfprefsd", "distnoted", "runningboardd", "powerd", "configd",
    ]

    let ownPID: Int32

    public init(ownPID: Int32) {
        self.ownPID = ownPID
    }

    public func refusal(of action: ProcessAction, on target: ActionTarget) -> Refusal? {
        if target.app == .macOS || (!target.isWholeApp && target.processes.contains(where: isEssential)) {
            return .partOfMacOS
        }
        if let firstMate = target.processes.first(where: { $0.id.pid == ownPID }) {
            let isFirstMate = !target.isWholeApp || firstMate.standaloneOwner == target.app
            if isFirstMate && action != .quit { return .isFirstMate }
            // Pausing the app that hosts First Mate can freeze First Mate too, leaving nobody to resume it.
            if !isFirstMate && action == .pause { return .hostsFirstMate }
        }
        if action == .restart {
            guard target.isWholeApp, case .application = target.app else { return .onlyAppsRestart }
        }
        return nil
    }

    /// The processes of an allowed target that may be signalled.
    func reachable(_ processes: [ProcessRecord]) -> [ProcessRecord] {
        processes.filter { $0.id.pid != ownPID && !isEssential($0) }
    }

    private func isEssential(_ process: ProcessRecord) -> Bool {
        process.id.pid <= 1 || (process.standaloneOwner == .macOS && Self.essentialPrograms.contains(process.name))
    }
}
