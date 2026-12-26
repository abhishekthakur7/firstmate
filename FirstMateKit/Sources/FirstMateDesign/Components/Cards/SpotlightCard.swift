import SwiftUI

/// The app that uses the most of something.
public struct SpotlightCard: View {
    @Environment(\.theme) private var theme
    let title: String
    let icon: Image
    let name: String
    let detail: String
    let value: String
    let remark: String
    let command: TableCommand?
    let onCommandHover: ((Bool) -> Void)?

    public init(
        title: String,
        icon: Image,
        name: String,
        detail: String,
        value: String,
        remark: String,
        command: TableCommand?,
        onCommandHover: ((Bool) -> Void)?
    ) {
        self.title = title
        self.icon = icon
        self.name = name
        self.detail = detail
        self.value = value
        self.remark = remark
        self.command = command
        self.onCommandHover = onCommandHover
    }

    public var body: some View {
        AnyView(theme.spotlight(self))
    }
}
