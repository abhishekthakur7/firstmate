import SwiftUI

public struct CaptionedLines<Content: View>: View {
    @Environment(\.theme) private var theme
    private let caption: String
    private let content: Content

    public init(_ caption: String, @ViewBuilder content: () -> Content) {
        self.caption = caption
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(caption).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
            content
        }
        .padding(.top, 4)
    }
}
