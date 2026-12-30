import FirstMateDesign
import FirstMateReadings
import Foundation

struct GPUWording {
    let voice: Voice

    var subtitle: String {
        voice.pick(plain: "What the graphics chip is drawing", terse: "What the graphics chip is working on")
    }

    var chartTitle: String { voice.pick(plain: "How busy the graphics chip has been", terse: "GPU load") }
    var chartUnavailable: String { "macOS does not report how busy the graphics chip is on this Mac." }
    var loadUnreported: String { voice.pick(plain: "macOS did not say.", terse: "Not reported") }
    var rankingTitle: String { voice.pick(plain: "Most graphics", terse: "Most GPU") }
    var graphicsColumn: String { voice.pick(plain: "Graphics", terse: "% GPU") }
    var topAppRemark: String { voice.pick(plain: "of the graphics chip’s time", terse: "of GPU time") }

    var graphicsMemoryCaption: String {
        voice.pick(plain: "For graphics, borrowed from main memory", terse: "For graphics, part of main memory")
    }

    var neuralEngineCaption: String {
        voice.pick(plain: "For the Neural Engine, which runs AI models", terse: "Neural Engine, used by AI models")
    }

    func opening(for verdict: GPUVerdict) -> Opening {
        let mood = MascotState(for: MacConcern(verdict))
        return switch verdict {
        case .unknown:
            ("The graphics chip keeps its load to itself.", "You can still see which apps use it.", mood)
        case .easy(let app?):
            ("The graphics chip has an easy job.", "Of your apps, \(app.name) uses it the most.", mood)
        case .easy(nil):
            ("The graphics chip has an easy job.", "No app is asking much of it.", mood)
        case .appWorkingHard(let app):
            ("\(app.name) is keeping the graphics chip busy.", "There is still room for other apps.", mood)
        case .busy:
            ("The graphics chip is busy.", "Several apps are sharing it, or macOS is using much of it.", mood)
        case .overloaded(let app?):
            (
                "\(app.name) is working the graphics chip hard.",
                "The chip has little to spare, so animations and video may stutter.",
                mood
            )
        case .overloaded(nil):
            ("The graphics chip is close to its limit.", "Animations and video may stutter.", mood)
        }
    }

    func remark(onLoad percent: Double) -> String {
        switch percent {
        case ..<10: voice.pick(plain: "Barely needed.", terse: "Mostly idle.")
        case ..<40: voice.pick(plain: "Comfortable, with plenty to spare.", terse: "Plenty of room left.")
        case ..<85: voice.pick(plain: "Busy, with some room to spare.", terse: "Busy, but keeping up.")
        default: voice.pick(plain: "Nearly everything it can do.", terse: "Close to its limit.")
        }
    }

    func chip(name: String?, cores: Int?) -> String? {
        let parts = [name, cores.map { "\($0) cores" }].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    func bytes(_ count: Int64) -> String { ByteText.memory(Double(count), in: voice).text }
}
