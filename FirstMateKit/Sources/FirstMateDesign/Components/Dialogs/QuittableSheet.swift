import AppKit
import SwiftUI

/// Lets the app quit while a dialog is open. AppKit refuses by default, which would also hold up
/// logging out.
struct QuittableSheet: NSViewRepresentable {
    private final class SheetView: NSView {
        override func viewDidMoveToWindow() {
            window?.preventsApplicationTerminationWhenModal = false
        }
    }

    func makeNSView(context: Context) -> NSView { SheetView() }
    func updateNSView(_ view: NSView, context: Context) {}
}
