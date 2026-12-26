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

    func makeNSView(context: Context) -> NSView { OcclusionObserver(isVisible: $isVisible) }
    func updateNSView(_ view: NSView, context: Context) {}
}

/// AppKit only announces changes, and a window that opens behind others may never have one. The state is therefore also
/// read when the view is added to a window.
private final class OcclusionObserver: NSView {
    @Binding private var isVisible: Bool

    init(isVisible: Binding<Bool>) {
        _isVisible = isVisible
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidMoveToWindow() {
        let center = NotificationCenter.default, change = NSWindow.didChangeOcclusionStateNotification
        center.removeObserver(self, name: change, object: nil)
        if let window { center.addObserver(self, selector: #selector(readOcclusion), name: change, object: window) }
        // SwiftUI adds the view during an update, when state must not be changed.
        Task { readOcclusion() }
    }

    @objc private func readOcclusion() {
        isVisible = window?.occlusionState.contains(.visible) ?? false
    }
}
