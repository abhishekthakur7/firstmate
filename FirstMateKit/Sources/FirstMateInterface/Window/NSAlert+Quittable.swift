import AppKit

extension NSAlert {
    /// AppKit otherwise refuses to quit for a logout or an update until the alert is answered.
    @discardableResult
    func runQuittableModal() -> NSApplication.ModalResponse {
        window.preventsApplicationTerminationWhenModal = false
        return runModal()
    }
}
