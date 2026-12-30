import AppKit
import FirstMateInterface
import FirstMateSystem

final class AppDelegate: NSObject, NSApplicationDelegate {
    let composition = Composition()
    private var menuBar: MenuBar?
    private let quitSignals = QuitSignals { NSApplication.shared.terminate(nil) }

    func applicationWillFinishLaunching(_ notification: Notification) {
        composition.menuBarPreferences.applyPresence()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        composition.look.applyAppearance()
        if SystemLoginItem.isLaunchingFirstMate { startAtLogin() }
        composition.monitor.start()
        menuBar = MenuBar(
            pages: composition.pages,
            readings: composition.readings,
            look: composition.look,
            preferences: composition.menuBarPreferences,
            actions: composition.popoverActions,
            history: composition.history,
            responsiveness: composition.responsiveness,
            openWindow: openWindow,
            openSettings: openSettings
        )
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        composition.menuBarPreferences.quitsWithWindow
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        composition.welcome.prepareToQuit()
        composition.processActions.close()
        Task {
            await composition.volumeMixer.close()
            await composition.archive.close()
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    /// At login the menu bar item is enough, so the window stays closed unless there is no menu bar item.
    private func startAtLogin() {
        if composition.menuBarPreferences.quitsWithWindow {
            MainWindow.open()
        } else {
            NSApplication.shared.windows.first { $0.identifier?.rawValue == MainWindow.id }?.close()
        }
    }

    private func openWindow(on page: Page.ID) {
        composition.navigation.show(page)
        MainWindow.open()
    }

    private func openSettings() {
        composition.navigation.show(Page.settingsID)
        MainWindow.open()
    }
}
