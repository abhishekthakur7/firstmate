import SwiftUI

public struct TableCommand: Identifiable {
    let title: String
    let symbol: String
    let shortcut: KeyboardShortcut?
    let isDestructive: Bool
    /// Offered as a small button on the row under the pointer.
    let isQuick: Bool
    let needsConfirmation: Bool
    let isEnabled: Bool
    let perform: () -> Void

    public var id: String { title }

    var menuTitle: String { needsConfirmation ? title + "…" : title }

    public init(
        title: String,
        symbol: String,
        shortcut: KeyboardShortcut?,
        isDestructive: Bool,
        isQuick: Bool,
        needsConfirmation: Bool,
        isEnabled: Bool,
        perform: @escaping () -> Void
    ) {
        self.title = title
        self.symbol = symbol
        self.shortcut = shortcut
        self.isDestructive = isDestructive
        self.isQuick = isQuick
        self.needsConfirmation = needsConfirmation
        self.isEnabled = isEnabled
        self.perform = perform
    }
}
