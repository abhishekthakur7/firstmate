import SwiftUI

public struct PermissionControl: View {
    public enum Status {
        case notAsked
        /// macOS is asking the user.
        case waiting
        case allowed
        case refused
    }

    @Environment(\.theme) private var theme
    let status: Status
    let ask: () -> Void
    let openSettings: () -> Void

    public init(status: Status, ask: @escaping () -> Void, openSettings: @escaping () -> Void) {
        self.status = status
        self.ask = ask
        self.openSettings = openSettings
    }

    public var body: some View {
        AnyView(theme.permissionControl(self)).fixedSize()
    }
}
