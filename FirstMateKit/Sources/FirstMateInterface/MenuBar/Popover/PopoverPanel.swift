import AppKit
import Observation
import SwiftUI

/// A window without a frame that hangs below the menu bar, takes the size of its content, and goes
/// away with Escape, a click anywhere else or a switch to another app. `NSPopover` would draw its
/// own surface around the theme's.
final class PopoverPanel: NSPanel {
    private static let distance: CGFloat = 6
    private static let margin: CGFloat = 8
    /// Clear space around the surface, for its shadow.
    private static let surround: CGFloat = 28

    private var monitors: [Any] = []
    /// The menu bar item the panel hangs from, in screen coordinates.
    private var anchor: CGRect = .zero
    /// The app the panel was opened over, and the one in front now.
    private var appBelow: NSRunningApplication?
    private var frontApp: NSRunningApplication?
    private var endOfBusiness: Task<Void, Never>?
    private let isBusy: () -> Bool
    private let dismissed: () -> Void

    /// - Parameter isBusy: Whether the panel has to outlast a switch to another app for now, because a dialog is
    ///   open or First Mate itself may be the reason for the switch. Has to be observable.
    init(content: some View, isBusy: @escaping () -> Bool, dismissed: @escaping () -> Void) {
        self.isBusy = isBusy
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
        watchForAppSwitches()
    }

    private func watchForAppSwitches() {
        appBelow = NSWorkspace.shared.frontmostApplication
        frontApp = appBelow
        // Losing key status would not do as a sign: a sheet takes it too, and so may a click on the menu bar item.
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(appSwitched), name: NSWorkspace.didActivateApplicationNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(dismissIfAppSwitched), name: NSWindow.didEndSheetNotification, object: self
        )
        endOfBusiness = Task { [weak self, isBusy] in
            for await isBusy in Observations({ isBusy() }) where !isBusy { self?.dismissIfAppSwitched() }
        }
    }

    override func close() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
        NSWorkspace.shared.notificationCenter.removeObserver(
            self, name: NSWorkspace.didActivateApplicationNotification, object: nil
        )
        NotificationCenter.default.removeObserver(self, name: NSWindow.didEndSheetNotification, object: self)
        endOfBusiness?.cancel()
        super.close()
    }

    @objc private func appSwitched(_ notification: Notification) {
        frontApp = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        // A click in a dialog brings First Mate itself forward, which is no switch away from the panel.
        if frontApp == .current { appBelow = frontApp }
        dismissIfAppSwitched()
    }

    @objc private func dismissIfAppSwitched() {
        guard attachedSheet == nil, !isBusy() else { return }
        // When the app below has quit, macOS brings the next one forward without the user having switched.
        if appBelow?.isTerminated == true { appBelow = frontApp }
        if frontApp != appBelow { dismissed() }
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
