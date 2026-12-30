import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

public struct MainWindow: View {
    public static let id = "main"

    private let pages: [Page]
    private let look: LookPreferences
    private let actions: ActionFlow
    private let history: HistoryLibrary
    private let responsiveness: LiveReading<ResponsivenessReading>
    private let alerts: AlertCenter
    private let permissions: PermissionCenter
    private let sharing: PictureSharing
    @Bindable private var navigation: Navigation
    /// A request can come before there is a field to answer it, from another page or with the window closed.
    @State private var answeredFocusRequests = 0

    public init(
        pages: [Page],
        look: LookPreferences,
        actions: ActionFlow,
        history: HistoryLibrary,
        responsiveness: LiveReading<ResponsivenessReading>,
        alerts: AlertCenter,
        permissions: PermissionCenter,
        sharing: PictureSharing,
        navigation: Navigation
    ) {
        self.pages = pages
        self.look = look
        self.actions = actions
        self.history = history
        self.responsiveness = responsiveness
        self.alerts = alerts
        self.permissions = permissions
        self.sharing = sharing
        self.navigation = navigation
    }

    public var body: some View {
        if let page = pages.first(where: { $0.id == navigation.selection }) {
            WindowShell(
                sections: sections,
                selection: $navigation.selection,
                showsSidebar: $navigation.showsSidebar,
                title: page.look.title,
                subtitle: page.subtitle(look.theme.voice),
                search: page.listsApps ? search : nil,
                share: page.id == Page.overviewID ? { sharing.openCard() } : nil
            ) {
                page.content().id(page.id)
            }
            .processActionDialogs(for: actions, theme: look.theme)
            .mascotMoments(from: actions, alerts: alerts)
            .shareDialog(for: sharing, look: look)
            .look(look)
            .environment(\.glossary, Glossary.definitions)
            .environment(history)
            .environment(responsiveness)
            .environment(navigation)
            .environment(\.revealRequests, navigation.revealRequests)
            .environment(alerts)
            .environment(permissions)
            .tracksWindowVisibility()
            .frame(minWidth: 1000, minHeight: 640)
        }
    }

    private var search: SearchContent {
        SearchContent(
            prompt: "Search apps",
            text: $navigation.searchText,
            isFocusRequested: navigation.searchFocusRequests != answeredFocusRequests,
            focusAnswered: { answeredFocusRequests = navigation.searchFocusRequests }
        )
    }

    private var sections: [SidebarSection] {
        pages.bySection.map { placement, pages in
            let items = pages.map { page in
                SidebarItem(
                    id: page.id,
                    title: page.look.title,
                    symbol: page.look.symbol,
                    subject: page.look.subject,
                    value: page.value
                )
            }
            return switch placement {
            case .top: SidebarSection(title: "", isFooter: false, items: items)
            case .section(let title): SidebarSection(title: title, isFooter: false, items: items)
            case .footer: SidebarSection(title: "", isFooter: true, items: items)
            }
        }
    }
}
