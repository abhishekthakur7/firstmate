import AppKit
import FirstMateInterface

extension MainWindow {
    /// Sends First Mate the event that a click in the Dock sends, because SwiftUI answers it by bringing back
    /// even a closed window. Launching the app again would do the same, but might open another copy of it.
    static func open() {
        let reopen = NSAppleEventDescriptor(
            eventClass: kCoreEventClass, eventID: kAEReopenApplication, targetDescriptor: .currentProcess(),
            returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID)
        )
        _ = try? reopen.sendEvent(options: .noReply, timeout: 1)
        NSApplication.shared.activate()
    }
}
