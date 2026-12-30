import FirstMateDesign
import FirstMateReadings
import Foundation

struct SensorWording {
    let voice: Voice

    var subtitle: String {
        voice.pick(plain: "Heat, fans and batteries", terse: "Temperatures, fans and accessory batteries")
    }
    var chartTitle: String { "CPU temperature" }
    var seriesName: String { "Hottest spot" }
    var chartUnavailable: String { "First Mate does not know where this chip reports its temperature." }
    var powerTitle: String { voice.pick(plain: "Electricity", terse: "Electrical") }

    // MARK: Verdict

    func opening(for verdict: SensorVerdict, in reading: SensorReading) -> Opening {
        let processor = reading.processor.map { "The hottest spot in the processor is at \(temperature($0))." }
        let detail = [processor, fanSentence(reading.fans)].compactMap(\.self).joined(separator: " ")
        return switch verdict {
        case .cool: ("Cool and comfortable.", detail, .steady)
        case .warm: (isEstimate(reading) ? "Warm, by estimate." : "Warm, but comfortable.", detail, .steady)
        case .hot: ("Your Mac is running hot.", detail, .hot)
        case .overheating: (overheatingTitle, overheatingDetail, MascotState(for: MacConcern(verdict)))
        case .unknown: ("No processor temperature here.", "First Mate does not know where this chip reports it.", .steady)
        }
    }

    var overheatingTitle: String { "Your Mac is too hot." }
    var overheatingDetail: String { "macOS is slowing it down until it cools. Give it some air and a break from heavy work." }

    /// An estimate is never called hot, however high, so warm from one can neither warn nor reassure.
    private func isEstimate(_ reading: SensorReading) -> Bool {
        reading.processor?.isEstimate ?? false
    }

    private func summary(of verdict: SensorVerdict, in reading: SensorReading) -> String {
        switch verdict {
        case .cool: "Cool"
        case .warm: isEstimate(reading) ? "Warm, by estimate" : "Warm, within normal range"
        case .hot: "Hot, above normal range"
        case .overheating: "Too hot, slowed down by macOS"
        case .unknown: "No processor sensor"
        }
    }

    /// The terse theme leaves the opening's title out of the popover, so the context has to give the verdict.
    func context(for verdict: SensorVerdict, in reading: SensorReading) -> String {
        voice.pick(plain: fanSentence(reading.fans) ?? "", terse: summary(of: verdict, in: reading))
    }

    func temperaturesNote(for verdict: SensorVerdict, in reading: SensorReading) -> String {
        let note = voice.pick(
            plain: "Up to about \(HeatLevel.highestNormal.temperatureText) is normal for the chip under heavy load.",
            terse: summary(of: verdict, in: reading)
        )
        guard reading.fans.isEmpty else { return note }
        return voice.pick(plain: "\(note) This Mac has no fans.", terse: "\(note) · No fans")
    }

    // MARK: Temperatures

    func temperature(_ sensor: TemperatureSensor) -> String {
        (sensor.isEstimate ? "~" : "") + sensor.celsius.temperatureText
    }

    func name(of sensor: TemperatureSensor) -> String {
        switch sensor.scope {
        case .hottestSpot where sensor.part != .elsewhereOnChip: "\(name(of: sensor.part)), hottest"
        case .average: "\(name(of: sensor.part)), average"
        case .hottestSpot, .whole: name(of: sensor.part)
        }
    }

    func name(of part: TemperatureSensor.Part) -> String {
        switch part {
        case .performanceCores: voice.pick(plain: "Fast cores", terse: "CPU performance")
        case .efficiencyCores: voice.pick(plain: "Efficient cores", terse: "CPU efficiency")
        case .processor: voice.pick(plain: "Processor", terse: "CPU")
        case .graphics: voice.pick(plain: "Graphics", terse: "GPU")
        case .elsewhereOnChip: voice.pick(plain: "Elsewhere on the chip", terse: "Other chip sensors")
        case .storage: "Storage"
        case .battery: "Battery"
        }
    }

    func remark(on level: HeatLevel) -> String {
        switch level {
        case .cool: "Cool"
        case .warm: "Warm"
        case .working: "Working"
        case .hot: "Hot"
        }
    }

    // MARK: Fans

    func name(of fan: Fan) -> String { "Fan \(fan.number)" }

    func speed(of fan: Fan) -> (value: String, unit: String) {
        fan.speed > 0 ? (whole(fan.speed), " rpm") : (voice.pick(plain: "Resting", terse: "Off"), "")
    }

    func range(of fan: Fan) -> String {
        fan.range.map { "\(whole($0.lowerBound)) to \(whole($0.upperBound)) rpm" } ?? "Range unknown"
    }

    var fanNote: String? {
        voice == .plain ? "macOS runs the fans. First Mate only reads their speed." : nil
    }

    private func fanSentence(_ fans: [Fan]) -> String? {
        guard !fans.isEmpty else { return nil }
        guard let effort = fans.compactMap(\.effort).max() else {
            return fans.allSatisfy { $0.speed == 0 } ? "The fans are resting." : "The fans are turning."
        }
        return switch effort {
        case ..<0.15: "The fans are barely turning."
        case ..<0.7: "The fans are helping."
        default: "The fans are working hard."
        }
    }

    // MARK: Electricity

    func name(of flow: PowerFlow) -> String {
        switch flow.place {
        case .wholeMac: "Whole Mac"
        case .battery: "Battery"
        case .adapter:
            flow.volts == nil ? "No adapter" : voice.pick(plain: "Adapter", terse: "Power adapter")
        }
    }

    func figures(of flow: PowerFlow) -> [String] {
        let current = flow.amperes.map { amperes in
            (flow.isCurrentEstimated ? "~" : "") + "\(number(abs(amperes), decimals: 2)) A" + direction(of: flow)
        }
        return [
            flow.watts.map { "\(number($0, decimals: 1)) W" } ?? "–",
            flow.volts.map { "\(number($0, decimals: 2)) V" } ?? "–",
            current ?? "–",
        ]
    }

    private func direction(of flow: PowerFlow) -> String {
        guard flow.place == .battery, let amperes = flow.amperes, amperes != 0 else { return "" }
        return amperes < 0 ? " out" : " in"
    }

    private func whole(_ value: Double) -> String { number(value, decimals: 0) }

    private func number(_ value: Double, decimals: Int) -> String {
        value.formatted(.number.precision(.fractionLength(decimals)))
    }
}
