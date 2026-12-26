import FirstMateReadings
import Foundation
import UserNotifications
import os

public struct NotificationPermission: PermissionGate {
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "permissions")

    public let permission = Permission.notifications
    public let settingsPane = URL(
        string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension?id=\(Bundle.main.bundleIdentifier ?? "")"
    )!

    public init() {}

    public func state() async -> PermissionState {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .refused
        default: .granted
        }
    }

    public func request() async -> PermissionState {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: .alert)
        } catch {
            Self.log.error("Could not ask about notifications: \(error, privacy: .public)")
        }
        return await state()
    }
}
