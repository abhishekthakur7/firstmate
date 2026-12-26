import SwiftUI

public struct WindowShell: View {
    @Environment(\.theme) private var theme
    private let content: ShellContent

    public init(
        sections: [SidebarSection],
        selection: Binding<String>,
        showsSidebar: Binding<Bool>,
        title: String,
        subtitle: String,
        search: SearchContent?,
        share: (() -> Void)?,
        @ViewBuilder page: () -> some View
    ) {
        content = ShellContent(
            sections: sections,
            selection: selection,
            showsSidebar: showsSidebar,
            title: title,
            subtitle: subtitle,
            search: search,
            share: share,
            page: AnyView(page().environment(\.searchQuery, search?.text.wrappedValue ?? ""))
        )
    }

    public var body: some View {
        AnyView(theme.shell(content))
            .font(theme.typography.body)
            .foregroundStyle(theme.palette.ink)
            .tint(theme.palette.action)
            .monospacedDigit()
            .background { SystemTitleBar() }
    }
}
