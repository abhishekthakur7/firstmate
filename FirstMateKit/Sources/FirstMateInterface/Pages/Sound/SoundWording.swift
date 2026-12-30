import FirstMateDesign
import FirstMateReadings
import Foundation

struct SoundWording {
    let voice: Voice

    var subtitle: String { voice.pick(plain: "How loud each app is", terse: "A separate volume for each app") }
    var listTitle: String { voice.pick(plain: "Apps with sound", terse: "Apps playing sound") }
    var advice: String { "Turn one down without touching the others." }
    var outputNote: String { "Set in macOS. Every app’s volume is a share of it." }

    var footnote: String {
        voice.pick(
            plain: """
                First Mate turns the sound down on its way to your speakers. It never records or keeps any of it.
                When you quit First Mate, every app goes back to its own volume.
                """,
            terse: """
                Audio passes through First Mate at the level you choose and is never recorded. \
                Every app returns to full volume when First Mate quits.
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
        case .outputHasMicrophone: return "Not with this output"
        case .failed: return "Volume not available"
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
                macOS needs your permission before one app can change another app’s sound. \
                Audio passes through, and nothing is recorded.
                """
        )
    }
    var permissionRequest: String { voice.pick(plain: "Allow Audio Access", terse: "Allow Audio Access…") }
    var permissionPlace: String { "Privacy & Security, then \(PermissionWording(voice: voice).settingsPaneName(for: .audio))" }

    var givenUpTitle: String { voice.pick(plain: "First Mate let go of the sound.", terse: "App volumes are off") }
    var givenUpText: String {
        "Changing the volume kept failing, so every app plays at its own volume again. Your levels are still saved."
    }
}
