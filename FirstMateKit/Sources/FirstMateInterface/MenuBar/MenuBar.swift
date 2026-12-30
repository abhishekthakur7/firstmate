import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import Observation

/// Keeps the menu bar items up to date with the chosen readings, and opens the popover from them.
public final class MenuBar {
    private struct Contents: Sendable {
        let theme: any Theme
        /// From left to right.
        let items: [(name: MenuBarReading.ID?, readings: [MenuBarReading])]
        let display: MenuBarDisplay
        let spacing: Double
    }

    private let popover: MenuBarPopover
    /// By name.
    private var items: [MenuBarReading.ID?: MenuBarItem] = [:]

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
        openSettings: @escaping () -> Void,
        quit: @escaping () -> Void
    ) {
        popover = MenuBarPopover(
            pages: pages.filter { $0.glance != nil || $0.popoverTab != nil },
            readings: readings, look: look, actions: actions, history: history,
            responsiveness: responsiveness,
            openWindow: openWindow, openSettings: openSettings, quit: quit
        )
        Task { [weak self] in
            let updates = Observations { Self.contents(of: pages, look: look, preferences: preferences) }
            for await contents in updates { self?.show(contents) }
        }
    }

    public func closePopover() {
        popover.close()
    }

    private static func contents(
        of pages: [Page],
        look: LookPreferences,
        preferences: MenuBarPreferences
    ) -> Contents {
        let theme = look.theme
        let readings = pages.menuBarReadings(chosenIn: preferences, voice: theme.voice)
        return Contents(
            theme: theme,
            items: preferences.presence.showsMenuBarItem
                ? preferences.arrangement.items(for: readings, display: preferences.display) : [],
            display: preferences.display,
            spacing: preferences.spacing
        )
    }

    private func show(_ contents: Contents) {
        arrange(contents.items.map(\.name))
        for (name, readings) in contents.items {
            items[name]?.show(
                .init(
                    readings: readings, display: contents.display, spacing: contents.spacing, themeID: contents.theme.id
                ),
                style: contents.theme.menuBar
            )
        }
    }

    /// Leaves alone the items that stay, because macOS forgets where the user dragged an item once it is removed.
    private func arrange(_ names: [MenuBarReading.ID?]) {
        guard Set(names) != Set(items.keys) else { return }
        popover.close()
        for (name, item) in items where !names.contains(name) {
            item.remove()
            items.removeValue(forKey: name)
        }
        // macOS puts each new item to the left of the ones before it.
        for name in names.reversed() where items[name] == nil {
            items[name] = MenuBarItem(name: name) { [popover] item, reading in popover.toggle(reading, below: item) }
        }
    }
}
