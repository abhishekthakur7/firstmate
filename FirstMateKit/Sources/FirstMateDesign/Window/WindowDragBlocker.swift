import AppKit
import SwiftUI

/// Placed behind a control in the title bar area, stops drags on that control from moving the window.
///
/// AppKit lets anything that SwiftUI draws there move the window, even a text field in which text is being selected.
/// It decides before the control receives the click, so the window is made immovable as soon as the pointer is over it.
struct WindowDragBlocker: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { WindowDragBlockerView() }
    func updateNSView(_ view: NSView, context: Context) {}
}

private final class WindowDragBlockerView: NSView {
    private var isBlocking = false

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self
        ))
        // A control that moves out from under a resting pointer gets no `mouseExited`.
        if let window, !bounds.contains(convert(window.mouseLocationOutsideOfEventStream, from: nil)) { unblock() }
    }

    override func mouseEntered(with event: NSEvent) {
        isBlocking = true
        window?.isMovable = false
    }

    override func mouseExited(with event: NSEvent) { unblock() }

    override func viewWillMove(toWindow newWindow: NSWindow?) { unblock() }

    private func unblock() {
        guard isBlocking else { return }
        isBlocking = false
        window?.isMovable = true
    }
}
