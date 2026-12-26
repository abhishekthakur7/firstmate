@MainActor
public protocol ProcessControl {
    func state(of process: ProcessIdentity) -> ProcessState
    func send(_ signal: ProcessSignal, to process: ProcessIdentity) -> SignalDelivery
    /// Does what the app's Quit command does. Returns false for a process that has no such command.
    func askToQuit(_ process: ProcessIdentity) -> Bool
    func openApp(at bundlePath: String) async -> Bool
}
