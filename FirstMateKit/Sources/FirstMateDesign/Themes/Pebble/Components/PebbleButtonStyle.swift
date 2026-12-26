import SwiftUI

struct PebbleButtonStyle: ButtonStyle {
    enum Kind {
        case plain, quiet, prominent, destructive, good, caution
    }

    @Environment(\.isEnabled) private var isEnabled
    let theme: PebbleTheme
    let kind: Kind
    var ink: Color?
    var height: CGFloat = 34

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: height > 30 ? 13.5 : 12.5, weight: .semibold))
            .foregroundStyle(ink ?? standardInk)
            .padding(.horizontal, height > 30 ? 16 : 11)
            .frame(height: height)
            .background { surface }
            .contentShape(.capsule)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .opacity(isEnabled ? 1 : 0.45)
    }

    private var standardInk: Color {
        switch kind {
        case .plain, .quiet: theme.palette.ink
        case .prominent, .destructive: theme.palette.actionInk
        case .good: PebbleTheme.goodInk
        case .caution: PebbleTheme.cautionInk
        }
    }

    @ViewBuilder private var surface: some View {
        switch kind {
        case .plain: PebbleCardSurface(theme: theme, radius: height / 2)
        case .quiet: Capsule().fill(theme.palette.well)
        case .prominent: Capsule().fill(theme.palette.action)
        case .destructive: Capsule().fill(theme.palette.problem)
        case .good: Capsule().fill(PebbleTheme.goodFill)
        case .caution: Capsule().fill(PebbleTheme.cautionFill)
        }
    }
}
