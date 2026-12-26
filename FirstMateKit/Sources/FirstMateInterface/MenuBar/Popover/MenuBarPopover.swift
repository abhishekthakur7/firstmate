import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// Opens and closes the popover. Its views exist only while it is open, so a closed one costs nothing.
final class MenuBarPopover {
    private let navigation = PopoverNavigation()
    private let content: (_ close: @escaping () -> Void) -> PopoverView
    private var panel: PopoverPanel?
    private var item: MenuBarItem?
    /// The tab the last click on the menu bar asked for. The user may have moved to another one since.
    private var requestedTab: PopoverTab.ID?

    init(
        pages: [Page],
        readings: OverviewReadings,
        look: LookPreferences,
        actions: ActionFlow,
        history: HistoryLibrary,
        responsiveness: LiveReading<ResponsivenessReading>,
        openWindow: @escaping () -> Void,
        openSettings: @escaping () -> Void
    ) {
        content = { [navigation] close in
            PopoverView(
                pages: pages, readings: readings, look: look, actions: actions, history: history,
                responsiveness: responsiveness, navigation: navigation,
                openWindow: { close(); openWindow() },
                openSettings: { close(); openSettings() }
            )
        }
    }

    /// A second click on the same reading closes the popover, and a click on another reading of the same item
    /// switches to its tab.
    ///
    /// - Parameter reading: `nil` opens the overview.
    func toggle(_ reading: MenuBarReading.ID?, below item: MenuBarItem) {
        let tab = reading ?? Page.overviewID
        if panel != nil, self.item === item, requestedTab == tab { return close() }
        navigation.tab = tab
        requestedTab = tab
        if panel != nil, self.item === item { return item.isHighlighted = true }
        close()
        guard let frame = item.frame else { return }
        let panel = PopoverPanel(content: content { [weak self] in self?.close() }) { [weak self] in
            self?.close()
        }
        self.panel = panel
        self.item = item
        item.isHighlighted = true
        panel.open(below: frame)
    }

    func close() {
        panel?.close()
        panel = nil
        item?.isHighlighted = false
        item = nil
    }
}
