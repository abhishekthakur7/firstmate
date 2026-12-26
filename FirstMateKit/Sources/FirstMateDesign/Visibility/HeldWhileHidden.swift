import SwiftUI

/// Shows a changing value, and keeps the last one while the window is hidden. SwiftUI would otherwise go on laying out
/// a window that nobody can see.
///
/// On a page with several readings, wrap each part on its own with only the value it shows. A new reading then redraws
/// just that part.
public struct HeldWhileHidden<Value, Content: View>: View {
    @Environment(\.isWindowVisible) private var isWindowVisible
    @State private var held = Held<Value>()
    private let latest: () -> Value?
    private let content: (Value?) -> Content

    public init(latest: @escaping () -> Value?, @ViewBuilder content: @escaping (Value?) -> Content) {
        self.latest = latest
        self.content = content
    }

    public var body: some View {
        content(shown)
    }

    private var shown: Value? {
        if isWindowVisible || held.value == nil { held.value = latest() }
        return held.value
    }
}

/// A class, so that a value can be kept while the body is evaluated without causing another update.
///
/// Usable from inline because the optimiser copies code that names it into other modules. Built with the Command
/// Line Tools, the app fails to link unless the class can be seen from there.
@usableFromInline final class Held<Value> {
    var value: Value?
}
