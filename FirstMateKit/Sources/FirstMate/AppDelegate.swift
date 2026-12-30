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
            openSettings: openSettings,
            quit: quit
        )
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        composition.menuBarPreferences.quitsWithWindow
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        composition.welcome.prepareToQuit()
        composition.processActions.close()
        // A call into Core Audio can hang, and the volume mixer with it. The history has to be saved all the same.
        let (closing, stopWaiting) = AsyncStream.makeStream(of: Never.self)
        Task {
            await composition.volumeMixer.close()
            stopWaiting.finish()
        }
        Task {
            try? await Task.sleep(for: .seconds(2))
            stopWaiting.finish()
        }
        Task {
            for await _ in closing {}
            await composition.archive.close()
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    /// The popover would cover the question, and closes whenever First Mate loses focus.
    func quit() {
        menuBar?.closePopover()
        composition.quitCommand.perform()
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
