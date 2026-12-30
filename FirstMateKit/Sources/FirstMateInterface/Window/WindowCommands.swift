import FirstMateDesign
import SwiftUI

public struct WindowCommands: Commands {
    @Environment(\.openWindow) private var openWindow
    @AppStorage(MacOSListing.key) private var listsMacOS = MacOSListing.isOnAtFirst
    private let pages: [Page]
    private let navigation: Navigation
    private let sharing: PictureSharing
    private let quit: () -> Void

    public init(pages: [Page], navigation: Navigation, sharing: PictureSharing, quit: @escaping () -> Void) {
        self.pages = pages
        self.navigation = navigation
        self.sharing = sharing
        self.quit = quit
    }

    public var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("About First Mate") { show(Page.aboutID) }
        }
        CommandGroup(replacing: .appSettings) {
            Button("Settings…") { show(Page.settingsID) }.keyboardShortcut(",")
        }
        CommandGroup(replacing: .appTermination) {
            Button("Quit First Mate", action: quit).keyboardShortcut("q")
        }
        CommandGroup(replacing: .importExport) {
            Button("Share Picture of Readings…") {
                openWindow(id: MainWindow.id)
                sharing.openCard()
            }
            .keyboardShortcut("e")
        }
        CommandGroup(after: .pasteboard) {
            Button("Copy Overview as Picture") {
                // The window shows that the picture was copied.
                openWindow(id: MainWindow.id)
                Task { await sharing.copyOverview() }
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
        }
        CommandGroup(after: .textEditing) {
            Button("Find App or Process", action: find).keyboardShortcut("f")
        }
        CommandGroup(replacing: .sidebar) {
            Button("Main Window") { openWindow(id: MainWindow.id) }.keyboardShortcut("0")
            Divider()
            ForEach(pages.menu, id: \.page.id) { page, numberKey in
                Button(page.look.title) { show(page.id) }
                    .keyboardShortcut(numberKey.map { KeyboardShortcut(KeyEquivalent(Character("\($0)"))) })
            }
            Divider()
            Toggle("Show macOS Processes", isOn: $listsMacOS).keyboardShortcut("p", modifiers: [.command, .option])
            Button(navigation.showsSidebar ? "Hide Sidebar" : "Show Sidebar") { navigation.showsSidebar.toggle() }
                .keyboardShortcut("s", modifiers: [.command, .control])
            Divider()
        }
    }

    private func show(_ page: Page.ID) {
        navigation.show(page)
        openWindow(id: MainWindow.id)
    }

    /// Goes to the first page with a search field when the current one has none.
    private func find() {
        let searchable = pages.filter(\.listsApps)
        guard let first = searchable.first else { return }
        show(searchable.contains { $0.id == navigation.selection } ? navigation.selection : first.id)
        navigation.focusSearch()
    }
}
