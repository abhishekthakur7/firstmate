import FirstMateDesign
import FirstMateReadings

struct PermissionWording {
    let voice: Voice

    func title(of permission: Permission) -> String {
        switch permission {
        case .notifications: "Notifications"
        case .audio: voice.pick(plain: "System audio", terse: "System audio recording")
        case .location: "Location"
        }
    }

    func note(for permission: Permission, state: PermissionState) -> String {
        switch state {
        case .granted: reason(for: permission)
        case .notAsked: "\(reason(for: permission)) \(loss(without: permission))"
        case .refused:
            "\(loss(without: permission)) macOS asks only once, so turn it on in System Settings, under \(settingsPaneName(for: permission))."
        }
    }

    private func reason(for permission: Permission) -> String {
        switch permission {
        case .notifications:
            voice.pick(
                plain: "So First Mate can tell you when an app misbehaves, or memory or disk space runs low.",
                terse: "Tells you when an app misbehaves, or memory or disk space runs low."
            )
        case .audio:
            voice.pick(
                plain: """
                    Needed to set the volume of each app. macOS counts that as recording, but the sound only passes \
                    through and is never saved.
                    """,
                terse: "Sets volume per app. Audio passes through and is never saved."
            )
        case .location:
            voice.pick(
                plain: """
                    macOS asks for this before it will reveal the name of your Wi-Fi network. Your position is \
                    never read.
                    """,
                terse: "macOS requires it to show the name of your Wi-Fi network. Your position is never read."
            )
        }
    }

    private func loss(without permission: Permission) -> String {
        switch permission {
        case .notifications: "Without it, alerts are only listed in First Mate."
        case .audio: "Without it, the Sound page can’t change an app’s volume."
        case .location: "Without it, the Network page can’t show your Wi-Fi network’s name."
        }
    }

    func settingsPaneName(for permission: Permission) -> String {
        switch permission {
        case .notifications: "Notifications"
        case .audio: "Screen & System Audio Recording"
        case .location: "Location Services"
        }
    }
}
