import CoreServices

/// Asks the window server what the Force Quit window shows: whether an app has left its events unanswered for
/// too long. An app that hangs while nothing is sent to it is therefore not found out until something is.
struct WindowServerLookup: Sendable {
    private typealias Connection = @convention(c) () -> Int32
    private typealias SerialNumber = @convention(c) (pid_t, UnsafeMutablePointer<ProcessSerialNumber>) -> OSStatus
    private typealias Unresponsive = @convention(c) (Int32, UnsafePointer<ProcessSerialNumber>) -> Bool

    private let connection: Connection? = PrivateFunction.named("CGSMainConnectionID")
    /// Public, but deprecated without a replacement.
    private let serialNumber: SerialNumber? = PrivateFunction.named("GetProcessForPID")
    private let unresponsive: Unresponsive? = PrivateFunction.named("CGSEventIsAppUnresponsive")

    /// False for a process that the window server does not know.
    func isUnresponsive(_ pid: Int32) -> Bool {
        guard let connection, let serialNumber, let unresponsive else { return false }
        var number = ProcessSerialNumber()
        guard serialNumber(pid, &number) == noErr else { return false }
        return unresponsive(connection(), &number)
    }
}
