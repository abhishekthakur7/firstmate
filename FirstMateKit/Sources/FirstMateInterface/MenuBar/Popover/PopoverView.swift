import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct PopoverView: View {
    /// Only pages with a glance or a popover tab.
    let pages: [Page]
    let readings: OverviewReadings
    let look: LookPreferences
    let actions: ActionFlow
    let history: HistoryLibrary
    let responsiveness: LiveReading<ResponsivenessReading>
    @Bindable var navigation: PopoverNavigation
    let openWindow: () -> Void
    let openSettings: () -> Void

    var body: some View {
        PopoverShell(
            tabs: tabs,
            selection: $navigation.tab,
            openWindow: openWindow,
            openSettings: openSettings,
            quit: { NSApplication.shared.terminate(nil) }
        ) {
            if let page = pages.first(where: { $0.id == navigation.tab }),
               let tab = page.glance?.tab ?? page.popoverTab?.content {
                tab().id(page.id)
            } else {
                PopoverOverview(pages: pages, readings: readings) { navigation.tab = $0.rawValue }
            }
        }
        .processActionDialogs(for: actions, theme: look.theme)
        .mascotMoments(from: actions)
        .look(look)
        .environment(\.glossary, Glossary.definitions)
        .environment(history)
        .environment(responsiveness)
        .tracksWindowVisibility()
    }

    private var tabs: [PopoverTab] {
        [tab(Page.overviewID, .overview)] + pages.map { tab($0.id, $0.look, title: $0.popoverTab?.title) }
    }

    private func tab(_ id: Page.ID, _ look: PageLook, title: String? = nil) -> PopoverTab {
        PopoverTab(id: id, title: title ?? look.title, symbol: look.symbol, subject: look.subject)
    }
}
