import SwiftUI

private struct PrefersReducedMotionKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// The setting in First Mate, as opposed to the one in macOS.
    public var prefersReducedMotion: Bool {
        get { self[PrefersReducedMotionKey.self] }
        set { self[PrefersReducedMotionKey.self] = newValue }
    }

    /// Everything that animates checks this one value.
    var reducesMotion: Bool { prefersReducedMotion || accessibilityReduceMotion || isPicture }
}
