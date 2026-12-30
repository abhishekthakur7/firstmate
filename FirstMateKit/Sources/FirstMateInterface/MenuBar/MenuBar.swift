import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import Observation

/// Keeps the menu bar items up to date with the chosen readings, and opens the popover from them.
public final class MenuBar {
    private struct Contents: Sendable {
        let theme: any Theme
        /// Those of each item, from left to right.
        let items: [[MenuBarReading]]
        let display: MenuBarDisplay
        let spacing: Double
    }

    private let popover: MenuBarPopover
    /// The readings of each item in `items`.
    private var arrangement: [[MenuBarReading.ID]] = []
    private var items: [MenuBarItem] = []

    /// - Parameter actions: The popover's own, so that its dialogs appear in it and not in the main window.
    public init(
        pages: [Page],
        readings: OverviewReadings,
        look: LookPreferences,
        preferences: MenuBarPreferences,
        actions: ActionFlow,
        history: HistoryLibrary,
        responsiveness: LiveReading<ResponsivenessReading>,
        openWindow: @escaping (Page.ID) -> Void,
        openSettings: @escaping () -> Void
    ) {
        popover = MenuBarPopover(
            pages: pages.filter { $0.glance != nil || $0.popoverTab != nil },
            readings: readings, look: look, actions: actions, history: history,
            responsiveness: responsiveness,
            openWindow: openWindow, openSettings: openSettings
        )
        Task { [weak self] in
            let updates = Observations { Self.contents(of: pages, look: look, preferences: preferences) }
            for await contents in updates { self?.show(contents) }
        }
    }

    private static func contents(
        of pages: [Page],
        look: LookPreferences,
        preferences: MenuBarPreferences
    ) -> Contents {
        let theme = look.theme
        let readings = pages.menuBarReadings(chosenIn: preferences, voice: theme.voice)
        let staysTogether = preferences.arrangement == .together || preferences.display == .icon || readings.isEmpty
        return Contents(
            theme: theme,
            items: !preferences.presence.showsMenuBarItem ? [] : staysTogether ? [readings] : readings.map { [$0] },
            display: preferences.display,
            spacing: preferences.spacing
        )
    }

    private func show(_ contents: Contents) {
        let arrangement = contents.items.map { $0.map(\.id) }
        if arrangement != self.arrangement { arrange(arrangement) }
        for (item, readings) in zip(items, contents.items) {
            item.show(
                .init(
                    readings: readings, display: contents.display, spacing: contents.spacing, themeID: contents.theme.id
                ),
                style: contents.theme.menuBar
            )
        }
    }

    /// A single item is kept when only its readings change, so that it does not lose its place.
    private func arrange(_ arrangement: [[MenuBarReading.ID]]) {
        let keepsSingleItem = arrangement.count == 1 && self.arrangement.count == 1
        self.arrangement = arrangement
        if keepsSingleItem { return }
        popover.close()
        items.forEach { $0.remove() }
        // macOS puts each new item to the left of the ones before it.
        items = arrangement.reversed().map { readings in
            MenuBarItem(name: arrangement.count > 1 ? readings.first : nil) { [popover] item, reading in
                popover.toggle(reading, below: item)
            }
        }
        .reversed()
    }
}
