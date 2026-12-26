import AppKit
import SwiftUI

private struct IsWindowVisibleKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    /// False while the window is closed, minimised, hidden or completely covered.
    public fileprivate(set) var isWindowVisible: Bool {
        get { self[IsWindowVisibleKey.self] }
        set { self[IsWindowVisibleKey.self] = newValue }
    }
}

extension View {
    /// Keeps `isWindowVisible` up to date for the views inside.
    public func tracksWindowVisibility() -> some View { modifier(WindowVisibility()) }
}

private struct WindowVisibility: ViewModifier {
    @State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .environment(\.isWindowVisible, isVisible)
            .background(OcclusionReader(isVisible: $isVisible))
    }
}

private struct OcclusionReader: NSViewRepresentable {
    @Binding var isVisible: Bool

    func makeNSView(context: Context) -> OcclusionObserver { OcclusionObserver(isVisible: $isVisible) }
    func updateNSView(_ view: OcclusionObserver, context: Context) {}
    static func dismantleNSView(_ view: OcclusionObserver, coordinator: ()) { view.retire() }
}

/// AppKit only announces changes, and a window that opens behind others may never have one. The state is therefore also
/// read when the view is added to a window.
private final class OcclusionObserver: NSView {
    private var isVisible: Binding<Bool>?

    init(isVisible: Binding<Bool>) {
        self.isVisible = isVisible
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    /// When the theme changes, SwiftUI puts a new observer in the window before it takes the old one out. Without this,
    /// the old one would have the last word and report the window as hidden.
    func retire() { isVisible = nil }

    override func viewDidMoveToWindow() {
        let center = NotificationCenter.default, change = NSWindow.didChangeOcclusionStateNotification
        center.removeObserver(self, name: change, object: nil)
        if let window { center.addObserver(self, selector: #selector(readOcclusion), name: change, object: window) }
        // SwiftUI adds the view during an update, when state must not be changed.
        Task { readOcclusion() }
    }

    @objc private func readOcclusion() {
        isVisible?.wrappedValue = window?.occlusionState.contains(.visible) ?? false
    }
}
