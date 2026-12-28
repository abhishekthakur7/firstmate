import AppKit
import SwiftUI

/// A window without a frame that hangs below the menu bar, takes the size of its content, and goes
/// away with Escape or a click anywhere else. `NSPopover` would draw its own surface around the theme's.
final class PopoverPanel: NSPanel {
    private static let distance: CGFloat = 6
    private static let margin: CGFloat = 8
    /// Clear space around the surface, for its shadow.
    private static let surround: CGFloat = 28

    private var monitors: [Any] = []
    /// The menu bar item the panel hangs from, in screen coordinates.
    private var anchor: CGRect = .zero
    private let dismissed: () -> Void

    init(content: some View, dismissed: @escaping () -> Void) {
        self.dismissed = dismissed
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        // macOS would outline the whole rectangle behind glass, so the surface casts its own.
        hasShadow = false
        hidesOnDeactivate = false
        level = .statusBar
        collectionBehavior = [.transient, .ignoresCycle, .fullScreenAuxiliary]
        let surface = content.padding(Self.surround)
        let host = NSHostingView(rootView: surface.onGeometryChange(for: CGSize.self, of: \.size) { [weak self] size in
            self?.fit(size)
        })
        host.sizingOptions = [.intrinsicContentSize]
        contentView = host
    }

    override var canBecomeKey: Bool { true }

    override func cancelOperation(_ sender: Any?) {
        dismissed()
    }

    /// AppKit shades the whole rectangle behind a sheet, which would show around the rounded surface.
    override func beginSheet(_ sheet: NSWindow, completionHandler: ((NSApplication.ModalResponse) -> Void)? = nil) {
        super.beginSheet(sheet, completionHandler: completionHandler)
        contentView?.superview?.subviews.filter { $0 !== contentView }.forEach { $0.isHidden = true }
    }

    func open(below anchor: CGRect) {
        self.anchor = anchor
        fit(contentView?.fittingSize ?? frame.size)
        makeKeyAndOrderFront(nil)
        watchForClicks()
    }

    override func close() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
        super.close()
    }

    private func fit(_ size: CGSize) {
        guard size.width > 0, let screen = NSScreen.screens.first(where: { $0.frame.intersects(anchor) }) else { return }
        let room = screen.visibleFrame.insetBy(dx: Self.margin - Self.surround, dy: 0)
        let x = min(max(anchor.midX - size.width / 2, room.minX), room.maxX - size.width)
        let top = anchor.minY - Self.distance + Self.surround
        setFrame(CGRect(x: x.rounded(), y: top - size.height, width: size.width, height: size.height), display: true)
    }

    private func watchForClicks() {
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown]
        monitors = [
            NSEvent.addGlobalMonitorForEvents(matching: clicks) { [weak self] _ in self?.dismissUnlessBusy() },
            NSEvent.addLocalMonitorForEvents(matching: clicks) { [weak self] event in
                if let self, event.window != self, event.window != attachedSheet { dismissUnlessBusy() }
                return event
            },
        ].compactMap(\.self)
    }

    /// A sheet has to be answered first, and a click on the menu bar item is for the item to handle.
    private func dismissUnlessBusy() {
        guard attachedSheet == nil, !anchor.containsPointer(at: NSEvent.mouseLocation) else { return }
        dismissed()
    }
}
