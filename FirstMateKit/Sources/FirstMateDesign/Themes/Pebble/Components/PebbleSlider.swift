import SwiftUI

struct PebbleSlider: View {
    private static let step = 0.05
    private static let knobSize: CGFloat = 28

    @Environment(\.theme) private var theme
    @FocusState private var isFocused: Bool
    @Binding var value: Double
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            let travel = max(geometry.size.width - Self.knobSize, 1)
            let position = travel * value
            ZStack(alignment: .leading) {
                Capsule().fill(theme.palette.track).frame(height: 14)
                Capsule().fill(color).frame(width: position + Self.knobSize / 2, height: 14)
                Circle()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.28), radius: 2.5, y: 1)
                    .overlay {
                        Circle().strokeBorder(theme.palette.action, lineWidth: 3).opacity(isFocused ? 0.6 : 0)
                    }
                    .frame(width: Self.knobSize, height: Self.knobSize)
                    .offset(x: position)
            }
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                value = min(max((drag.location.x - Self.knobSize / 2) / travel, 0), 1)
            })
        }
        .frame(height: 30)
        .focusable(interactions: .activate)
        .focused($isFocused)
        .focusEffectDisabled()
        .onMoveCommand { direction in
            switch direction {
            case .left, .down: value = max(value - Self.step, 0)
            case .right, .up: value = min(value + Self.step, 1)
            @unknown default: break
            }
        }
        .accessibilityRepresentation { Slider(value: $value, in: 0...1, step: Self.step) }
    }
}
