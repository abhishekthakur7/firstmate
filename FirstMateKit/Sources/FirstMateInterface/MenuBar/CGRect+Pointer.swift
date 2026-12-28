import AppKit

extension CGRect {
    /// For a rectangle and a location in screen coordinates. Unlike `contains`, this counts the top edge and not the
    /// bottom one: with the pointer against the top of the screen, its y is the screen's height.
    func containsPointer(at location: CGPoint) -> Bool {
        NSMouseInRect(location, self, false)
    }
}
