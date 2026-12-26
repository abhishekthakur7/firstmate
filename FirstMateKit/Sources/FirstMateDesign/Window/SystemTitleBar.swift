import AppKit
import SwiftUI

/// Placed behind a window's content, lets a double-click on the system's title bar also undo Fill. macOS itself only
/// fills the screen, and a second double-click does not bring the window back.
struct SystemTitleBar: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { DoubleClickMonitor() }
    func updateNSView(_ view: NSView, context: Context) {}
}

private final class DoubleClickMonitor: NSView {
    private var monitor: Any?

    override func viewDidMoveToWindow() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = window == nil ? nil : NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            guard let window = self?.window, event.window == window, event.clickCount == 2,
                TitleBarDoubleClick.chosen == .enlarge, window.titleBarIsClicked(by: event)
            else { return event }
            TitleBarDoubleClick.enlarge.perform(on: window)
            return nil
        }
    }
}

extension NSWindow {
    /// False for controls in the title bar, and for content that extends under it.
    fileprivate func titleBarIsClicked(by event: NSEvent) -> Bool {
        guard !styleMask.contains(.fullScreen), event.locationInWindow.y > contentLayoutRect.maxY,
            let contentView, let clicked = contentView.superview?.hitTest(event.locationInWindow),
            !clicked.isDescendant(of: contentView), !(clicked is NSButton)
        else { return false }
        // A search item keeps its field outside its `view`.
        let controls = toolbar?.items.flatMap { [$0.view, ($0 as? NSSearchToolbarItem)?.searchField] } ?? []
        return !controls.contains { $0.map(clicked.isDescendant) ?? false }
    }
}
