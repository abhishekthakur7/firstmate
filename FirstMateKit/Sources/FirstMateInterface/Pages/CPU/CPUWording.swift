import FirstMateDesign
import FirstMateReadings
import Foundation

struct CPUWording {
    let voice: Voice

    var subtitle: String {
        voice.pick(plain: "What is keeping the processor busy", terse: "What the processor is working on")
    }

    var userLabel: String { voice.pick(plain: "Your apps", terse: "User") }
    var loadLabel: String { voice.pick(plain: "Load", terse: "Load average") }
    var loadNote: String { voice.pick(plain: "over 1, 5 and 15 minutes", terse: "Over 1, 5 and 15 minutes") }
    var chartTitle: String { voice.pick(plain: "How busy the processor has been", terse: "CPU load") }
    var rankingTitle: String { voice.pick(plain: "Most processor", terse: "Most CPU") }

    func opening(for verdict: CPUVerdict) -> Opening {
        let mood = MascotState(for: MacConcern(verdict))
        return switch verdict {
        case .steady:
            ("The processor has an easy job.", "It has plenty to spare.", mood)
        case .appWorkingHard(let app):
            ("\(app.name) is working hard.", "Your Mac can handle it.", mood)
        case .busy:
            ("Your Mac is busy.", "Several apps are sharing the work, or macOS is doing much of it.", mood)
        case .overloaded(let app?):
            ("\(app.name) is working hard.", "Your Mac has little to spare, so other apps may feel slow.", mood)
        case .overloaded(nil):
            (
                "Your Mac is close to its limit.",
                "Several apps are sharing the work, or macOS is doing much of it. Some apps may feel slow.",
                mood
            )
        }
    }

    func remark(onLoad percent: Double) -> String {
        switch percent {
        case ..<15: voice.pick(plain: "Hardly working.", terse: "Mostly idle.")
        case ..<30: voice.pick(plain: "A quarter of what it can do.", terse: "Plenty of room.")
        case ..<42: voice.pick(plain: "A third of what it can do.", terse: "Plenty of room.")
        case ..<60: voice.pick(plain: "Half of what it can do.", terse: "Busy, but keeping up.")
        case ..<85: voice.pick(plain: "Most of what it can do.", terse: "Busy, but keeping up.")
        default: voice.pick(plain: "Nearly everything it can do.", terse: "Close to its limit.")
        }
    }

    func loadAverages(_ load: LoadAverage) -> String {
        [load.oneMinute, load.fiveMinutes, load.fifteenMinutes]
            .map(loadFigure)
            .joined(separator: voice.pick(plain: " · ", terse: "  "))
    }

    func oneMinuteLoad(_ load: LoadAverage) -> String { loadFigure(load.oneMinute) }

    private func loadFigure(_ load: Double) -> String {
        load.formatted(.number.precision(.fractionLength(voice == .plain ? 1 : 2)))
    }

    func coreLabel(_ kind: CoreCluster.Kind, count: Int) -> String {
        switch kind {
        case .performance: voice.pick(plain: "\(count) fast cores", terse: "\(count) performance")
        case .efficiency: voice.pick(plain: "\(count) efficient cores", terse: "\(count) efficiency")
        }
    }

    func coresDetail(chipName: String, givesTopSpeeds: Bool) -> String {
        givesTopSpeeds ? "\(chipName), top speeds" : chipName
    }

    func topSpeed(_ gigahertz: Double) -> String {
        "\(gigahertz.formatted(.number.precision(.fractionLength(2)))) GHz"
    }

    func coresUsed(_ percent: Double) -> String {
        let cores = percent / 100
        let plain = switch cores {
        case ..<0.15: "a sliver of one core"
        case ..<0.75: "part of one core"
        case ..<1.25: "about one core"
        case ..<1.75: "about one and a half cores"
        default: "about \(cores.formatted(.number.precision(.fractionLength(0)))) cores"
        }
        return voice.pick(plain: plain, terse: "of one core")
    }
}
