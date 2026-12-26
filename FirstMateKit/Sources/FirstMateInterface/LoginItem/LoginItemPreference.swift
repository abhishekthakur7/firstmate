import AppKit
import FirstMateReadings
import Observation
import os

/// Whether First Mate opens at login. macOS stores the choice, and the user can also change it in System Settings.
@Observable
public final class LoginItemPreference {
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "login")

    private let item: any LoginItem
    private(set) var state: LoginItemState
    private(set) var lastChangeFailed = false

    public init(item: any LoginItem) {
        self.item = item
        state = item.state()
        Task { [weak self] in
            for await _ in NSApplication.activations { self?.refresh() }
        }
    }

    func setEnabled(_ isEnabled: Bool) {
        do {
            try item.setEnabled(isEnabled)
            lastChangeFailed = false
        } catch {
            Self.log.error("Could not change the login item: \(error, privacy: .public)")
            lastChangeFailed = true
        }
        refresh()
    }

    func openSettings() {
        NSWorkspace.shared.open(item.settingsPane)
    }

    private func refresh() {
        state = item.state()
    }
}
