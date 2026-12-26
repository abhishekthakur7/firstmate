import SwiftUI

/// Acts as the title bar behind what a theme draws at the top of the window. Controls in front of it work as usual, but
/// labels must turn off hit testing.
///
/// AppKit does not do this by itself: it ignores double-clicks on a title bar whose background is hidden, and knows
/// nothing of a header that is taller than the title bar.
struct TitleBarArea: View {
    var body: some View {
        Color.clear
            .contentShape(.rect)
            .gesture(WindowDragGesture())
            .gesture(TapGesture(count: 2).onEnded {
                guard let window = NSApplication.shared.currentEvent?.window else { return }
                TitleBarDoubleClick.chosen.perform(on: window)
            })
            .allowsWindowActivationEvents()
            .accessibilityHidden(true)
    }
}
