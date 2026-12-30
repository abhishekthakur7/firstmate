import FirstMateInterface
import SwiftUI

@main
struct FirstMateApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        let composition = delegate.composition
        Window("First Mate", id: MainWindow.id) {
            MainWindow(
                pages: composition.pages,
                look: composition.look,
                actions: composition.windowActions,
                history: composition.history,
                responsiveness: composition.responsiveness,
                alerts: composition.alerts,
                permissions: composition.permissions,
                sharing: composition.sharing,
                navigation: composition.navigation
            )
        }
        .defaultSize(width: 1152, height: 1010)
        .windowToolbarStyle(.unified)
        .defaultLaunchBehavior(composition.welcome.isDue ? .suppressed : .automatic)
        .commands {
            WindowCommands(
                pages: composition.pages, navigation: composition.navigation, sharing: composition.sharing,
                quit: delegate.quit
            )
        }
        Window("Welcome to First Mate", id: OnboardingWindow.id) {
            OnboardingWindow(
                look: composition.look,
                permissions: composition.permissions,
                menuBar: composition.menuBarPreferences,
                readingPages: composition.readingPages,
                loginItem: composition.loginItem,
                record: composition.welcome
            )
        }
        .defaultLaunchBehavior(composition.welcome.isDue ? .presented : .suppressed)
        .restorationBehavior(.disabled)
        .defaultPosition(.center)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .windowBackgroundDragBehavior(.enabled)
        .commandsRemoved()
    }
}
