import FirstMateDesign

struct LoginItemWording {
    let voice: Voice

    var title: String { voice.pick(plain: "Open when you log in", terse: "Open at login") }

    func note(for preference: LoginItemPreference) -> String {
        if preference.state == .blocked {
            return "Switched off in System Settings. Switch First Mate on there, under Login Items."
        }
        if preference.lastChangeFailed { return "macOS did not accept the change." }
        return voice.pick(
            plain: "Readings and alerts start right away. The window stays closed if First Mate is in the menu bar.",
            terse: "Readings and alerts start at login. With a menu bar item, the window stays closed."
        )
    }
}
