import AppKit
import FirstMateReadings
import ServiceManagement

public struct SystemLoginItem: LoginItem {
    public let settingsPane = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension")!

    public init() {}

    /// Only known while the app finishes launching.
    @MainActor public static var isLaunchingFirstMate: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent, event.eventID == kAEOpenApplication else {
            return false
        }
        return event.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
    }

    public func state() -> LoginItemState {
        switch SMAppService.mainApp.status {
        case .enabled: .on
        case .requiresApproval: .blocked
        default: .off
        }
    }

    public func setEnabled(_ isEnabled: Bool) throws {
        if isEnabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
