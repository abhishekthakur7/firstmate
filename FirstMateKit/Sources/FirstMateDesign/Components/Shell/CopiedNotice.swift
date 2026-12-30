import SwiftUI

/// Hidden from VoiceOver because it soon goes away again. Whoever shows it announces it too.
public struct CopiedNotice: View {
    @Environment(\.theme) private var theme
    private let isShown: Bool

    public init(isShown: Bool) {
        self.isShown = isShown
    }

    public var body: some View {
        ZStack {
            if isShown {
                Label("Copied", systemImage: "checkmark")
                    .font(theme.typography.emphasis)
                    .foregroundStyle(theme.palette.ink)
                    .padding(.horizontal, 16)
                    .frame(height: 36)
                    .background(theme.palette.card, in: .capsule)
                    .overlay { Capsule().strokeBorder(theme.palette.line) }
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isShown)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
