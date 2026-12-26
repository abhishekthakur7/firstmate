public protocol ProcessLister: Sendable {
    func runningProcesses() async -> [ProcessRecord]
}
