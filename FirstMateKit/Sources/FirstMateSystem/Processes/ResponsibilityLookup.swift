import Darwin

/// Finds the process that macOS holds responsible for another, as its privacy prompts do.
struct ResponsibilityLookup: Sendable {
    private typealias Function = @convention(c) (pid_t) -> pid_t

    private let function: Function? = PrivateFunction.named("responsibility_get_pid_responsible_for_pid")

    func responsiblePID(for pid: Int32) -> Int32? {
        guard let pid = function?(pid), pid > 0 else { return nil }
        return pid
    }
}
