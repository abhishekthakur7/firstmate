import SwiftUI

public struct Card<Content: View>: View {
    @Environment(\.theme) private var theme
    @Environment(\.isPicture) private var isPicture
    private let title: String
    private let detail: String?
    private let switcher: AnyView?
    private let accessory: AnyView?
    private let content: Content

    public init(
        _ title: String,
        detail: String? = nil,
        switcher: AnyView? = nil,
        accessory: AnyView? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.detail = detail
        self.switcher = switcher
        self.accessory = accessory
        self.content = content()
    }

    public var body: some View {
        AnyView(theme.card(CardContent(
            title: title,
            detail: detail,
            switcher: switcher,
            accessory: isPicture ? nil : accessory,
            content: AnyView(content)
        )))
    }
}
