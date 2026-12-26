import SwiftUI

/// The window and the popover share components. The popover asks for the compact form.
public enum ContentScale: Sendable {
    case full
    case compact
}

private struct ContentScaleKey: EnvironmentKey {
    static let defaultValue = ContentScale.full
}

extension EnvironmentValues {
    public var contentScale: ContentScale {
        get { self[ContentScaleKey.self] }
        set { self[ContentScaleKey.self] = newValue }
    }
}
