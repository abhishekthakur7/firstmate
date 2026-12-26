import SwiftUI

public struct PopoverShell<Page: View>: View {
    @Environment(\.theme) private var theme
    private let tabs: [PopoverTab]
    private let selection: Binding<PopoverTab.ID>
    private let openWindow: () -> Void
    private let openSettings: () -> Void
    private let quit: () -> Void
    private let page: Page

    public init(
        tabs: [PopoverTab],
        selection: Binding<PopoverTab.ID>,
        openWindow: @escaping () -> Void,
        openSettings: @escaping () -> Void,
        quit: @escaping () -> Void,
        @ViewBuilder page: () -> Page
    ) {
        self.tabs = tabs
        self.selection = selection
        self.openWindow = openWindow
        self.openSettings = openSettings
        self.quit = quit
        self.page = page()
    }

    public var body: some View {
        AnyView(theme.popover(PopoverContent(
            tabs: tabs,
            selection: selection,
            page: AnyView(page),
            openWindow: openWindow,
            openSettings: openSettings,
            quit: quit
        )))
        .environment(\.contentScale, .compact)
        .font(theme.typography.body)
        .foregroundStyle(theme.palette.ink)
        .tint(theme.palette.action)
        .monospacedDigit()
        .fixedSize()
    }
}
