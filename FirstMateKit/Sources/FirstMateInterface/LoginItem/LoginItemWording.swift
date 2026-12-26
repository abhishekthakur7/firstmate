import FirstMateDesign

struct LoginItemWording {
    let voice: Voice

    var title: String { voice.pick(plain: "Open when you log in", terse: "Open at login") }

    func note(for preference: LoginItemPreference) -> String {
        if preference.state == .blocked { return "Switched off in System Settings, under Login Items." }
        if preference.lastChangeFailed { return "macOS did not accept the change." }
        return voice.pick(plain: "So history has no gaps.", terse: "Starts quietly, so history has no gaps.")
    }
}
