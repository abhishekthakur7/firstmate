import FirstMateReadings
import UserNotifications

extension UNNotificationCategory {
    /// macOS takes a notification's buttons from its category. The titles name the app, so each set of
    /// titles needs a category of its own.
    convenience init(_ buttons: [AlertNotice.Button]) {
        self.init(
            identifier: buttons.map(\.title).joined(separator: "|"),
            actions: buttons.map { button in
                UNNotificationAction(
                    identifier: button.choice.rawValue,
                    title: button.title,
                    options: button.choice == .notToday ? [] : .foreground
                )
            },
            intentIdentifiers: []
        )
    }
}
