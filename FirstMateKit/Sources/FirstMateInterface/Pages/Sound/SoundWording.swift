import FirstMateDesign
import FirstMateReadings
import Foundation

struct SoundWording {
    let voice: Voice

    var subtitle: String { voice.pick(plain: "How loud each app is", terse: "A separate volume for each app") }
    var listTitle: String { "Apps with sound" }
    var advice: String { "Turn one down without touching the others." }
    var outputNote: String { "Set in macOS. Every app’s volume is a share of it." }

    var footnote: String {
        voice.pick(
            plain: """
                First Mate turns the sound down on its way to your speakers. It never saves any of it.
                When you quit First Mate, every app goes back to its own volume. The levels you set return the next \
                time you open it, but mutes do not.
                """,
            terse: """
                Audio passes through First Mate at the level you choose and is never saved. \
                Every app returns to its own volume when First Mate quits. \
                Levels are restored at the next launch, mutes are not.
                """
        )
    }

    func headline(playing count: Int) -> String {
        switch count {
        case 0: return "Nothing is playing right now."
        case 1: return "One app is playing sound."
        default:
            let number = NumberFormatter.localizedString(from: count as NSNumber, number: .spellOut)
            return "\(number.prefix(1).uppercased())\(number.dropFirst()) apps are playing sound."
        }
    }

    func status(isPlaying: Bool, isMuted: Bool, refusal: SoundRefusal?) -> String {
        switch refusal {
        case .outputHasMicrophone: return "Output not supported"
        case .failed: return "Can’t change volume"
        case nil: break
        }
        if isMuted { return "Muted" }
        return isPlaying ? "Playing" : "Quiet"
    }

    var quietTitle: String { voice.pick(plain: "It is quiet in here.", terse: "Nothing is playing") }
    var quietText: String {
        voice.pick(
            plain: "When an app plays something, you can set its volume here without touching the others.",
            terse: "Apps appear here as soon as they make a sound."
        )
    }

    var permissionTitle: String {
        voice.pick(plain: "Volume needs your permission.", terse: "First Mate can’t adjust app volume yet")
    }
    var permissionText: String {
        voice.pick(
            plain: """
                macOS treats per-app volume as audio recording. \
                First Mate passes the sound through and keeps none of it.
                """,
            terse: """
                macOS treats per-app volume as audio recording, so it needs your permission. \
                Audio passes through, and nothing is saved.
                """
        )
    }
    var permissionRequest: String { "Allow Audio Access…" }
    var permissionPlace: String {
        let pane = PermissionWording(voice: voice).settingsPaneName(for: .audio)
        return "Turn on First Mate in Privacy & Security, under \(pane)."
    }

    var givenUpTitle: String {
        voice.pick(plain: "First Mate let go of the sound.", terse: "App volume control stopped working")
    }
    var givenUpText: String {
        "Changing the volume kept failing, so every app plays at its own volume again, even those you muted. "
            + "Try again to go back to the volumes you set."
    }
}
