import SwiftUI

/// Cards side by side, all equally wide and equally tall.
public struct CardRow<Content: View>: View {
    @Environment(\.theme) private var theme
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack(alignment: .top, spacing: theme.metrics.cardSpacing) { content }
            .fixedSize(horizontal: false, vertical: true)
    }
}
