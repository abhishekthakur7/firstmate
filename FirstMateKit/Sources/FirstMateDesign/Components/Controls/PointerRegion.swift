import AppKit
import SwiftUI

/// Tells whether the pointer really is over a view. AppKit does not always report that it left, for
/// example when the window moves out from under it, so the last hover event may be out of date.
public struct PointerRegion: NSViewRepresentable {
    public final class Reference {
        fileprivate weak var view: NSView?

        public init() {}

        public var containsPointer: Bool {
            guard let view, let window = view.window else { return false }
            let point = view.convert(window.mouseLocationOutsideOfEventStream, from: nil)
            guard view.visibleRect.contains(point) else { return false }
            // Any window of the app will do, because menus and tooltips open on top of the view.
            let topmost = NSWindow.windowNumber(at: NSEvent.mouseLocation, belowWindowWithWindowNumber: 0)
            return NSApplication.shared.window(withWindowNumber: topmost) != nil
        }
    }

    private let reference: Reference

    /// Place it in the background of the view to watch.
    public init(_ reference: Reference) {
        self.reference = reference
    }

    public func makeNSView(context: Context) -> NSView { NSView() }

    public func updateNSView(_ view: NSView, context: Context) {
        reference.view = view
    }
}
