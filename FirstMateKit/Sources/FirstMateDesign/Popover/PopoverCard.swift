import SwiftUI

public struct PopoverCardContent {
    public let title: String?
    public let content: AnyView
}

public struct PopoverCard<Content: View>: View {
    @Environment(\.theme) private var theme
    private let title: String?
    private let content: Content

    public init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        AnyView(theme.popoverCard(PopoverCardContent(title: title, content: AnyView(content))))
    }
}
