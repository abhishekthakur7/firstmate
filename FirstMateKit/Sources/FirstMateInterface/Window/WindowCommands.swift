import FirstMateDesign
import SwiftUI

public struct WindowCommands: Commands {
    @Environment(\.openWindow) private var openWindow
    @AppStorage(MacOSListing.key) private var listsMacOS = MacOSListing.isOnAtFirst
    private let pages: [Page]
    private let navigation: Navigation
    private let sharing: PictureSharing

    public init(pages: [Page], navigation: Navigation, sharing: PictureSharing) {
        self.pages = pages
        self.navigation = navigation
        self.sharing = sharing
    }

    public var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("About First Mate") { show(Page.aboutID) }
        }
        CommandGroup(replacing: .appSettings) {
            Button("Settings…") { show(Page.settingsID) }.keyboardShortcut(",")
        }
        CommandGroup(replacing: .importExport) {
            Button("Export Share Card…") {
                openWindow(id: MainWindow.id)
                sharing.openCard()
            }
            .keyboardShortcut("e")
        }
        CommandGroup(after: .pasteboard) {
            Button("Copy Overview as Picture") { Task { await sharing.copyOverview() } }
                .keyboardShortcut("c", modifiers: [.command, .shift])
        }
        CommandGroup(after: .textEditing) {
            Button("Find App or Process") { navigation.focusSearch() }.keyboardShortcut("f")
        }
        CommandGroup(replacing: .sidebar) {
            Button("Main Window") { openWindow(id: MainWindow.id) }.keyboardShortcut("0")
            Divider()
            ForEach(pages.menu, id: \.page.id) { page, numberKey in
                Button(page.look.title) { show(page.id) }
                    .keyboardShortcut(numberKey.map { KeyboardShortcut(KeyEquivalent(Character("\($0)"))) })
            }
            Divider()
            Toggle("macOS Processes", isOn: $listsMacOS).keyboardShortcut("p", modifiers: [.command, .option])
            Button(navigation.showsSidebar ? "Hide Sidebar" : "Show Sidebar") { navigation.showsSidebar.toggle() }
                .keyboardShortcut("s", modifiers: [.command, .control])
            Divider()
        }
    }

    private func show(_ page: Page.ID) {
        navigation.show(page)
        openWindow(id: MainWindow.id)
    }
}
