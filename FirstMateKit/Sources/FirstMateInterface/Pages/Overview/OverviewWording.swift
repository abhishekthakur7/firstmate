import FirstMateDesign
import FirstMateReadings
import Foundation

struct OverviewWording {
    let voice: Voice

    var subtitle: String { voice.pick(plain: "How this Mac is doing", terse: "How this Mac is doing right now") }
    var waiting: String { voice.pick(plain: "Taking the first reading…", terse: "Waiting…") }
    var busiestDetail: String {
        voice.pick(plain: "100% is one processor core, fully busy", terse: "Percent of one core")
    }

    var topAppsDetail: String {
        voice.pick(plain: "Amounts of data are estimated from average rates", terse: "Data amounts are estimates")
    }

    func topAppsTitle(over coverage: HistoryCoverage) -> String {
        let period: HistoryCoverage = coverage == .sinceLaunch ? .today : coverage
        return "Top apps " + period.title(in: voice).lowercasedFirst
    }

    /// - Parameter coverage: Nil when saved history could not be read.
    func noTopApps(over coverage: HistoryCoverage?) -> String {
        switch coverage {
        case nil: "First Mate can’t read its history of today. It will try again."
        case .sinceLaunch: "There is no record of the day while history is off. You can turn it on in Settings."
        case .today, .days, .since: "No app has stood out so far today."
        }
    }

    func name(of measure: TopAppsToday.Measure) -> String {
        switch measure {
        case .processor: voice.pick(plain: "Processor", terse: PageLook.cpu.title)
        case .energy: PageLook.energy.title
        case .network: PageLook.network.title
        case .disk: PageLook.disk.title
        }
    }

    func figure(of entry: TopAppsToday.Entry, percentDecimals: Int) -> String {
        switch entry.measure {
        case .processor:
            let percent = entry.average.percent(decimals: percentDecimals)
            return voice.pick(plain: "averaged \(percent) of a core", terse: "\(percent) avg")
        case .energy:
            let energy = EnergyWording(voice: voice)
            return voice.pick(
                plain: "about \(energy.watts(entry.average)) on average",
                terse: "\(energy.estimatedWatts(entry.average)) avg"
            )
        case .network:
            return amount(of: entry) { voice.pick(plain: "about \($0) moved", terse: "~\($0)") }
        case .disk:
            return amount(of: entry) {
                voice.pick(plain: "about \($0) read and written", terse: "~\($0) read + written")
            }
        }
    }

    private func amount(of entry: TopAppsToday.Entry, words: (String) -> String) -> String {
        if let total = entry.estimatedTotal { return words(ByteText.storage(total, decimals: 1).text) }
        let rate = ByteText.rate(entry.average).text
        return voice.pick(plain: "averaged \(rate)", terse: "\(rate) avg")
    }

    func status(
        for verdict: MacVerdict,
        freeStorage: Double?
    ) -> (title: String, detail: String, tone: StatusBanner.Tone) {
        switch verdict {
        case .gathering:
            return (brief("Still getting to know this Mac."), "The first verdict arrives in a moment.", .neutral)
        case .steady(let hasConfirmedRoom):
            let room = voice.pick(
                plain: "Nothing needs your attention. Memory, processor and storage all have room.",
                terse: "Memory, processor and storage have room to spare."
            )
            let unreported = "Nothing in what macOS reported needs your attention. It left out memory, storage or both."
            return (brief("All steady."), hasConfirmedRoom ? room : unreported, .good)
        case .coping(let concern):
            let words = words(for: concern.cause, freeStorage: freeStorage)
            return (brief(words.title), words.detail, .busy)
        case .inTrouble(let concern):
            let words = words(for: concern.cause, freeStorage: freeStorage)
            return (brief(words.title), words.detail, .problem)
        }
    }

    func detailsTitle(for concern: MacConcern) -> String {
        let page: PageLook = switch concern.cause {
        case .memory: .memory
        case .battery: .energy
        case .storage: .disk
        case .processor: .cpu
        case .graphics: .gpu
        case .heat: .sensors
        }
        return voice.pick(plain: "Show \(page.title)", terse: "Show Details")
    }

    /// The terse voice drops the full stop.
    func brief(_ sentence: String) -> String {
        voice.pick(plain: sentence, terse: sentence.hasSuffix(".") ? String(sentence.dropLast()) : sentence)
    }

    private func words(for cause: MacConcern.Cause, freeStorage: Double?) -> (title: String, detail: String) {
        switch cause {
        case .memory(let verdict):
            return words(for: verdict)
        case .storage(let verdict):
            return words(for: verdict.space, free: freeStorage)
        case .battery(let verdict):
            let opening = EnergyWording(voice: voice).opening(for: verdict)
            return (opening.title, opening.detail)
        case .processor(let verdict):
            let opening = CPUWording(voice: voice).opening(for: verdict)
            return (opening.title, opening.detail)
        case .graphics(let verdict):
            let opening = GPUWording(voice: voice).opening(for: verdict)
            return (opening.title, opening.detail)
        case .heat:
            let sensors = SensorWording(voice: voice)
            return (sensors.overheatingTitle, sensors.overheatingDetail)
        }
    }

    /// The Memory page's own opening names the app first. On Overview the title has to say that the
    /// problem is memory.
    private func words(for verdict: MemoryVerdict) -> (title: String, detail: String) {
        let sharing = "Several apps are sharing it."
        return switch verdict {
        case .short(let app?):
            ("Memory is nearly full.", "\(holding(app)) Quitting it should free most of that.")
        case .short(nil):
            ("Memory is nearly full.", "\(sharing) Quit one you don’t need.")
        case .tight(let app?):
            ("Memory is getting full.", "\(holding(app)) Your Mac still copes.")
        case .tight(nil), .comfortable, .unknown:
            ("Memory is getting full.", "\(sharing) Your Mac still copes.")
        }
    }

    private func holding(_ usage: AppUsage<MemoryFigures>) -> String {
        "\(usage.app.name) is holding \(usage.total.text { ByteText.memory($0.footprint, in: voice).text })."
    }

    private func words(for space: DiskVerdict.Space, free: Double?) -> (title: String, detail: String) {
        let left = free.map { DiskWording(voice: voice).size($0).text }
        if space == .nearlyFull {
            return (
                left.map { "Only \($0) of storage left." } ?? "Your storage is nearly full.",
                "macOS slows down when the disk is full. Emptying the Trash is a quick first step."
            )
        }
        return ("Storage is getting low.", (left.map { "\($0) is free. " } ?? "") + "Worth clearing out something large soon.")
    }

    func remark(on verdict: MemoryVerdict, pressure: MemoryPressure?) -> String {
        guard pressure != nil else { return voice.pick(plain: "macOS did not say how it copes.", terse: "Pressure unknown") }
        let name = MemoryWording(voice: voice).name(of: pressure)
        return switch verdict {
        case .comfortable, .unknown: voice.pick(plain: "Enough to go around.", terse: "\(name) pressure")
        case .tight: voice.pick(plain: "Squeezing things to fit.", terse: "\(name) pressure")
        case .short: voice.pick(plain: "Quit an app to free some.", terse: "\(name) pressure")
        }
    }

    func remark(on space: DiskVerdict.Space) -> String {
        switch space {
        case .plenty: voice.pick(plain: "Plenty of room left.", terse: "Plenty of room")
        case .gettingLow: voice.pick(plain: "Worth clearing out soon.", terse: "Getting low")
        case .nearlyFull: voice.pick(plain: "Hardly any room left.", terse: "Nearly full")
        case .unknown: voice.pick(plain: "macOS did not say how full it is.", terse: "Not reported")
        }
    }

    func remark(on battery: BatteryState) -> String {
        let energy = EnergyWording(voice: voice)
        let status = energy.status(of: battery.activity), remark = energy.remark(on: battery.activity)
        return switch battery.activity {
        case .draining(_?), .charging(_?): brief("\(status), \(remark).")
        case .draining(nil), .charging(nil), .full, .holding: voice.pick(plain: remark, terse: status)
        }
    }

    /// When all amounts share a unit, only the last one shows it.
    func amounts(_ parts: [(label: String, bytes: Double)]) -> [ReadingCard.Fact] {
        let texts = parts.map { ByteText.memory($0.bytes, in: voice) }
        let sharesUnit = Set(texts.map(\.unit)).count == 1
        return zip(parts, texts).enumerated().map { index, pair in
            let isLast = index == parts.count - 1
            return ReadingCard.Fact(pair.0.label, sharesUnit && !isLast ? pair.1.number : pair.1.text)
        }
    }
}
