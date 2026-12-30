import FirstMateDesign
import FirstMateReadings
import Foundation

struct MemoryWording {
    let voice: Voice

    var subtitle: String { voice.pick(plain: "What is filling it up", terse: "Which apps are holding memory") }
    var compositionTitle: String { voice.pick(plain: "What it is made of", terse: "By type") }
    var appsLabel: String { voice.pick(plain: "Apps", terse: "App") }
    var cachedLabel: String { voice.pick(plain: "Cached files", terse: "Cached") }
    var swapAllocatedLabel: String { voice.pick(plain: "Room set aside", terse: "Set aside on disk") }
    var byAppTitle: String { voice.pick(plain: "Who is holding your memory", terse: "Memory by app") }
    var chartTitle: String { voice.pick(plain: "How full memory has been", terse: "Memory used") }
    var usedSeries: String { voice.pick(plain: "In use", terse: "Used") }

    func amount(_ bytes: Double) -> ByteText { .memory(bytes, in: voice) }
    func wholeAmount(_ bytes: Double) -> ByteText { .memory(bytes, decimals: 0) }

    func usedUnit(_ unit: String, total: Double) -> String {
        voice.pick(plain: " \(unit) of \(wholeAmount(total).number)", terse: " \(unit)")
    }

    func percentUsed(_ percent: Double) -> String {
        voice.pick(plain: "\(percent.wholePercent) in use", terse: "\(percent.wholePercent) used")
    }

    func byAppDetail(sum: Double) -> String {
        voice.pick(
            plain: "\(amount(sum).text) in all. Part of it is squeezed or on disk, so it can be more than what is in use.",
            terse: "\(amount(sum).text), including compressed and swapped"
        )
    }

    func opening(for verdict: MemoryVerdict, in reading: MemoryReading) -> Opening {
        let used = "\(amount(reading.composition.used).text) of \(wholeAmount(reading.composition.total).text)"
        let mood = MascotState(for: MacConcern(verdict))
        return switch verdict {
        case .comfortable where reading.usedPercent < 60:
            ("Plenty of memory left.", "\(used) is in use.", mood)
        case .comfortable:
            ("Memory is doing fine.", "\(used) is in use, and your Mac is not short of room.", mood)
        case .tight(let app?):
            ("\(app.app.name) is filling your memory.", holding(app) + " Your Mac still copes.", mood)
        case .tight(nil):
            ("Memory is getting full.", "Several apps are sharing it. Your Mac still copes.", mood)
        case .short(let app?):
            (
                "\(app.app.name) is filling your memory.",
                "Memory is nearly full. \(holding(app)) Quitting it should free most of that.",
                mood
            )
        case .short(nil):
            ("Memory is nearly full.", "Several apps are sharing it. Quit one you don’t need.", mood)
        case .unknown:
            ("\(used) is in use.", "macOS did not say whether that is a strain.", mood)
        }
    }

    private func holding(_ app: AppUsage<MemoryFigures>) -> String {
        let footprint = app.total.text { amount($0.footprint).text }
        return "It holds \(footprint) in \(voice.processCount(app.processes.count))."
    }

    func remark(on verdict: MemoryVerdict, total: Double) -> String {
        let remark = switch verdict {
        case .comfortable: voice.pick(plain: "Enough to go around.", terse: "Enough to go around.")
        case .tight: voice.pick(plain: "Your Mac is squeezing things to fit.", terse: "Getting tight.")
        case .short:
            voice.pick(
                plain: "Nearly full. Quit an app to free some.",
                terse: "Not enough to go around. Quit an app to free some."
            )
        case .unknown: ""
        }
        return voice.pick(plain: remark, terse: "of \(wholeAmount(total).text). \(remark)")
    }

    func name(of pressure: MemoryPressure?) -> String {
        switch pressure {
        case .normal: "Normal"
        case .high: "High"
        case .critical: "Critical"
        case nil: "Not reported"
        }
    }

    func swapRemark(_ swap: SwapSpace?) -> String {
        guard let swap else { return voice.pick(plain: "macOS did not say.", terse: "Not reported") }
        return swap.used == 0
            ? voice.pick(plain: "Nothing has had to move to storage.", terse: "Nothing on disk")
            : voice.pick(plain: "Parked on your storage to make room.", terse: "Moved to disk to make room")
    }

    func share(_ fraction: Double) -> String {
        let plain = switch fraction {
        case ..<0.05: "a sliver of your memory"
        case ..<0.15: "about a tenth of your memory"
        case ..<0.22: "about a fifth of your memory"
        case ..<0.29: "about a quarter of your memory"
        case ..<0.4: "about a third of your memory"
        case ..<0.6: "about half of your memory"
        default: "most of your memory"
        }
        return voice.pick(plain: plain, terse: "in memory")
    }
}
