import AppKit

extension NSWindow {
    private static let frameBeforeFillKey = "frameBeforeFill"

    /// Fills the screen, or restores the frame from before, which is stored so that it outlives the app.
    ///
    /// AppKit has no public call for Fill, and `zoom(_:)` cannot shrink a window that already filled the screen when it
    /// opened.
    func toggleFill() {
        guard let available = screen?.visibleFrame else { return }
        let defaults = UserDefaults.standard
        if frame == available {
            let before = defaults.string(forKey: Self.frameBeforeFillKey).map(NSRectFromString) ?? .zero
            let smaller = available.insetBy(dx: available.width / 8, dy: available.height / 8)
            setFrame(available.intersects(before) ? before : smaller, display: true, animate: true)
        } else {
            defaults.set(NSStringFromRect(frame), forKey: Self.frameBeforeFillKey)
            setFrame(available, display: true, animate: true)
        }
    }
}
