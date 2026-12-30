import FirstMateDesign
import FirstMateReadings
import Foundation

struct EnergyWording {
    let voice: Voice

    var subtitle: String { voice.pick(plain: "Where the power goes", terse: "What uses your power") }
    var powerTitle: String { "Power draw" }
    var batteryTitle: String { "Battery level" }
    var chartUnavailable: String { "This Mac does not report its power use." }
    var healthTitle: String { "Battery health" }
    var cyclesLabel: String { voice.pick(plain: "Charge cycles", terse: "Cycles") }
    var rankingTitle: String { "Most power" }

    func watts(_ watts: Double) -> String { "\(number(watts)) W" }

    static func wholeWatts(_ watts: Double) -> String {
        "\(watts.formatted(.number.precision(.fractionLength(0)))) W"
    }

    /// Per-app power is always an estimate.
    func estimatedWatts(_ watts: Double) -> String { "~" + self.watts(watts) }

    func number(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(1))) }

    func duration(_ time: TimeInterval) -> String {
        Duration.seconds(time).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }

    func opening(for verdict: EnergyVerdict) -> Opening {
        let leader = verdict.leader.map {
            "\($0.app.name) uses \(portion($0.share)) of the power that apps are using."
        } ?? "No app stands out for the power it uses."
        let mood = MascotState(for: MacConcern(verdict))
        return switch verdict.situation {
        case .onBattery(let time?): ("About \(duration(time)) of battery left.", leader, mood)
        case .onBattery(nil): ("Running on the battery.", leader, mood)
        case .runningLow(let time?): ("Only about \(duration(time)) of battery left.", leader, mood)
        case .runningLow(nil): ("The battery is running low.", leader, mood)
        case .charging(let time?): ("Charging, and full in about \(duration(time)).", leader, mood)
        case .charging(nil): ("Plugged in and charging.", leader, mood)
        case .full: ("Plugged in, with a full battery.", leader, mood)
        case .holding(let charge): ("Plugged in, with the battery at \(charge.wholePercent).", leader, mood)
        case .withoutBattery: ("Plugged in, with no battery.", leader, mood)
        }
    }

    private func portion(_ share: Double) -> String {
        switch share {
        case ..<0.29: "about a quarter"
        case ..<0.42: "about a third"
        case ..<0.6: "about half"
        case ..<0.9: "most"
        default: "nearly all"
        }
    }

    func status(of activity: BatteryState.Activity) -> String {
        switch activity {
        case .draining: "On battery"
        case .charging: "Charging"
        case .full: "Fully charged"
        case .holding: "Plugged in"
        }
    }

    func remark(on activity: BatteryState.Activity) -> String {
        switch activity {
        case .draining(let time?): "~\(duration(time)) left"
        case .charging(let time?): "~\(duration(time)) until full"
        case .draining(nil), .charging(nil):
            voice.pick(plain: "Still working out how long.", terse: "Estimating time")
        case .full: voice.pick(plain: "Nothing left to top up.", terse: "Not charging")
        case .holding: voice.pick(plain: "Not charging right now.", terse: "Not charging")
        }
    }

    func sourceName(_ source: PowerSource) -> String {
        switch source {
        case .battery: "Battery"
        case .adapter(let watts?): "\(watts) W adapter"
        case .adapter(nil): "Mains"
        case .backupSupply: "Backup supply"
        }
    }

    var sleepBlockersTitle: String { voice.pick(plain: "Keeping your Mac awake", terse: "Preventing sleep") }

    func line(for blocker: SleepBlocker) -> String {
        switch blocker.reason {
        case .playingSound: "\(blocker.app.name), playing sound"
        case .usingMicrophone: "\(blocker.app.name), using the microphone"
        case .stated(let words): "\(blocker.app.name): “\(words)”"
        case nil: blocker.app.name
        }
    }

    func badge(for state: EnergyState) -> String {
        switch state {
        case .preventingSleep: voice.pick(plain: "Keeps Mac awake", terse: "Prevents sleep")
        case .napping: voice.pick(plain: "Napping", terse: "App Nap")
        }
    }

    func remark(onPower watts: Double, average: Double?) -> String {
        guard let average else { return voice.pick(plain: "For the whole Mac.", terse: "Whole Mac") }
        return switch watts / average {
        case 1.25...: voice.pick(plain: "Above the average so far.", terse: "Above average")
        case ..<0.75: voice.pick(plain: "Below the average so far.", terse: "Below average")
        default: voice.pick(plain: "Near the average so far.", terse: "Near average")
        }
    }

    func topAppRemark(share: Double) -> String {
        let whole = voice.pick(plain: "of what apps use", terse: "of app power")
        let decimals = share < 0.1 ? 1 : 0
        return "\((share * 100).percent(decimals: decimals)) \(whole)"
    }

    func remark(on health: BatteryHealth) -> String {
        if health.condition == .serviceRecommended {
            return voice.pick(plain: "Worth having looked at.", terse: "Service recommended")
        }
        guard let capacity = health.maximumCapacity else {
            return voice.pick(plain: "macOS does not say how much it holds.", terse: "Capacity unknown")
        }
        let plain = switch capacity {
        case 95...: "As good as new."
        case 80...: "In good shape."
        default: "It holds less than it used to."
        }
        return voice.pick(plain: plain, terse: "Of original capacity")
    }

    func condition(_ condition: BatteryHealth.Condition) -> String {
        switch condition {
        case .normal: "Normal"
        case .serviceRecommended: voice.pick(plain: "Service advised", terse: "Service")
        }
    }
}
