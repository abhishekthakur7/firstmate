import FirstMateReadings
import Foundation
import UserNotifications
import os

/// Create this before the app has finished launching. Otherwise macOS drops the click on a notification that
/// opened First Mate.
public final class NotificationCenterNotifier: NSObject, AlertNotifier {
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "notifications")

    public let responses: AsyncStream<AlertResponse>
    private let respond: AsyncStream<AlertResponse>.Continuation
    /// By identifier. Setting categories replaces them all, so notifications delivered at the same time have to
    /// know of each other's.
    private let categories = OSAllocatedUnfairLock<[String: UNNotificationCategory]>(uncheckedState: [:])

    public override init() {
        (responses, respond) = AsyncStream.makeStream()
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    public func deliver(_ notice: AlertNotice) async {
        let content = UNMutableNotificationContent()
        content.title = notice.title
        content.body = notice.body
        content.userInfo = AlertResponse.context(of: notice)
        content.categoryIdentifier = await register(UNNotificationCategory(notice.buttons))
        if let picture = notice.picture.flatMap({ Self.attachment($0, id: notice.id) }) {
            content.attachments = [picture]
        }
        do {
            try await UNUserNotificationCenter.current()
                .add(UNNotificationRequest(identifier: notice.id.uuidString, content: content, trigger: nil))
        } catch {
            Self.log.error("Could not deliver a notice: \(error, privacy: .public)")
        }
    }

    /// Keeps the earlier categories, because earlier notifications take their buttons from them.
    private func register(_ category: UNNotificationCategory) async -> String {
        let center = UNUserNotificationCenter.current()
        let known = await center.notificationCategories()
        if !known.contains(where: { $0.identifier == category.identifier }) {
            categories.withLockUnchecked { categories in
                for category in known.union([category]) { categories[category.identifier] = category }
                center.setNotificationCategories(Set(categories.values))
            }
            // Setting categories returns before they are in place. Reading them back waits for that, so the
            // notification does not appear without its buttons.
            _ = await center.notificationCategories()
        }
        return category.identifier
    }

    /// macOS moves the file away once the notification is accepted.
    private static func attachment(_ picture: Data, id: UUID) -> UNNotificationAttachment? {
        let file = FileManager.default.temporaryDirectory.appending(path: "\(id).png")
        do {
            try picture.write(to: file)
            return try UNNotificationAttachment(identifier: "picture", url: file)
        } catch {
            log.error("Could not attach a picture: \(error, privacy: .public)")
            return nil
        }
    }
}

extension NotificationCenterNotifier: UNUserNotificationCenterDelegate {
    /// Without this, macOS shows nothing while First Mate is the frontmost app.
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list]
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let context = response.notification.request.content.userInfo
        guard let answer = AlertResponse(action: response.actionIdentifier, context: context) else { return }
        respond.yield(answer)
    }
}
