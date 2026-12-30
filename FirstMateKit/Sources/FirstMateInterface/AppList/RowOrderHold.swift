import SwiftUI

extension View {
    /// Keeps `order` set while the pointer is being used over the view.
    func holdsRowOrder(_ order: Binding<RowOrder?>, as current: @escaping () -> RowOrder) -> some View {
        modifier(RowOrderHold(order: order, current: current))
    }
}

/// Lets go of the order once the pointer rests, so that a list left under it stays true.
private struct RowOrderHold: ViewModifier {
    private static let rest = Duration.seconds(4)

    @State private var pointer: CGPoint?
    @Binding var order: RowOrder?
    let current: () -> RowOrder

    func body(content: Content) -> some View {
        content
            .onContinuousHover { phase in
                switch phase {
                case .active(let location):
                    // Redrawing the rows can report a pointer that has not moved.
                    guard location != pointer else { return }
                    pointer = location
                    if order == nil { order = current() }
                case .ended:
                    pointer = nil
                    order = nil
                }
            }
            .task(id: pointer) {
                guard pointer != nil, (try? await Task.sleep(for: Self.rest)) != nil else { return }
                order = nil
            }
    }
}
