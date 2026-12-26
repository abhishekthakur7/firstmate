import FirstMateDesign
import FirstMateReadings
import Foundation

/// An alert names the app, gives one number and suggests one thing to do.
struct AlertWording {
    let voice: Voice

    // MARK: Notifications

    func title(of alert: RaisedAlert) -> String {
        switch alert.cause {
        case .busyProcessor(let app, _):
            voice.pick(plain: "\(app.name) is keeping the processor busy", terse: "\(app.name) keeps the CPU busy")
        case .growingMemory(let app, _, _):
            voice.pick(plain: "\(app.name) keeps growing", terse: "\(app.name) keeps taking memory")
        case .memoryPressure:
            "Memory is nearly full"
        case .heavyWriting(let app, let bytes):
            "\(app.name) wrote \(storage(bytes)) in \(within(alert.window))"
        case .heavyTraffic(let app, let bytes):
            voice.pick(
                plain: "\(app.name) moved \(storage(bytes)) in \(within(alert.window))",
                terse: "\(app.name) transferred \(storage(bytes)) in \(within(alert.window))"
            )
        }
    }

    func detail(of alert: RaisedAlert) -> String {
        switch alert.cause {
        case .busyProcessor(_, let percent):
            return voice.pick(
                plain: "It has averaged \(percent.wholePercent) of a core for \(duration(alert.window)).",
                terse: "It has averaged \(percent.wholePercent) CPU for the last \(duration(alert.window))."
            )
        case .growingMemory(_, let growth, let footprint):
            return voice.pick(
                plain: "It took \(memory(growth)) more memory in the last \(period(alert.window)).",
                terse: "It grew by \(memory(growth)) in the last \(period(alert.window)) and now holds \(memory(footprint))."
            )
        case .memoryPressure(_, let holder?, let footprint):
            return "\(holder.name) is holding \(memory(footprint)). Quitting it should free most of that."
        case .memoryPressure(_, nil, _):
            return "Several apps are sharing it. Quitting one you are not using should help."
        case .heavyWriting, .heavyTraffic:
            return voice.pick(
                plain: "Open First Mate to see whether it is still going.",
                terse: "Your limit is \(storage(alert.limit)) in \(within(alert.window))."
            )
        }
    }

    /// Quit and Not Today both concern one app, so an alert without one has no buttons.
    func buttons(for alert: RaisedAlert) -> [AlertNotice.Button] {
        guard let app = alert.app else { return [] }
        return [.init(.quit, title: "Quit \(app.name)…"), .init(.notToday, title: "Not Today")]
    }

    // MARK: Recent alerts

    var listTitle: String { "Recent alerts" }

    func summary(of alert: RaisedAlert) -> String {
        switch alert.cause {
        case .busyProcessor(let app, _):
            return voice.pick(
                plain: "\(app.name) kept the processor busy for \(duration(alert.window)).",
                terse: "\(app.name) kept the CPU busy"
            )
        case .growingMemory(let app, let growth, _):
            return voice.pick(
                plain: "\(app.name) grew by \(memory(growth)) in \(within(alert.window)).",
                terse: "\(app.name) grew by \(memory(growth))"
            )
        case .memoryPressure(let pressure, let holder, let footprint):
            let holding = holder.map { " \($0.name) was holding \(memory(footprint))." } ?? ""
            return voice.pick(
                plain: "Memory was nearly full.\(holding)",
                terse: "Memory pressure was \(name(of: pressure))"
            )
        case .heavyWriting(let app, let bytes):
            return voice.pick(
                plain: "\(app.name) wrote \(storage(bytes)) in \(within(alert.window)).",
                terse: "\(app.name) wrote \(storage(bytes))"
            )
        case .heavyTraffic(let app, let bytes):
            return voice.pick(
                plain: "\(app.name) moved \(storage(bytes)) in \(within(alert.window)).",
                terse: "\(app.name) transferred \(storage(bytes))"
            )
        }
    }

    func emptyList(keeping retention: HistoryRetention) -> String {
        switch retention {
        case .off: "No alerts since First Mate opened."
        case .oneDay: "No alerts in the last day."
        default: "No alerts in the last \(retention.name)."
        }
    }

    // MARK: Settings

    var settingsNote: String {
        voice.pick(
            plain: "You get one notification per problem, with the name of the app. Not Today silences one alert "
                + "for one app until tomorrow.",
            terse: "First Mate mentions a problem once, then stays quiet about it until it clears. Not Today silences "
                + "one alert for one app until tomorrow."
        )
    }

    func ruleTitle(_ kind: AlertKind) -> String {
        switch kind {
        case .busyProcessor: "Busy processor"
        case .growingMemory: "Growing memory"
        case .memoryPressure: voice.pick(plain: "Memory nearly full", terse: "Memory pressure")
        case .heavyWriting: voice.pick(plain: "Heavy writing", terse: "Heavy disk writes")
        case .heavyTraffic: voice.pick(plain: "Heavy traffic", terse: "Heavy network use")
        }
    }

    func ruleNote(_ rule: AlertRule) -> String {
        switch rule.kind {
        case .busyProcessor: "An app averages more than the limit for \(duration(rule.window))."
        case .growingMemory: "An app keeps taking more."
        case .memoryPressure: "The Mac itself runs short."
        case .heavyWriting: "An app writes more than the limit."
        case .heavyTraffic: "An app transfers more than the limit."
        }
    }

    /// The words around a rule's limit and window. Memory pressure has no window.
    func sentence(for kind: AlertKind) -> (opening: String, middle: String?) {
        switch kind {
        case .busyProcessor: ("Tell me when an app averages more than", "of a core for")
        case .growingMemory: ("Tell me when an app grows by", "within")
        case .memoryPressure: ("Tell me when memory pressure becomes", nil)
        case .heavyWriting: ("Tell me when an app writes more than", "within")
        case .heavyTraffic: ("Tell me when an app moves more than", "within")
        }
    }

    func limit(_ limit: Double, for kind: AlertKind) -> String {
        switch kind {
        case .busyProcessor: limit.wholePercent
        case .growingMemory: ByteText.memory(limit, decimals: limit < Self.gibibyte ? 1 : 0).text
        case .memoryPressure: name(of: MemoryPressure(rawValue: Int(limit)) ?? .critical)
        case .heavyWriting, .heavyTraffic: storage(limit)
        }
    }

    /// For places where the limit stands alone, without the sentence that says what it applies to.
    func limitLabel(_ rule: AlertRule) -> String {
        let limit = limit(rule.limit, for: rule.kind)
        return switch rule.kind {
        case .busyProcessor: "\(limit) CPU"
        case .growingMemory, .heavyWriting, .heavyTraffic: "\(limit) in \(within(rule.window))"
        case .memoryPressure: limit.capitalized
        }
    }

    func window(_ window: TimeInterval, for kind: AlertKind) -> String {
        kind == .busyProcessor ? duration(window) : within(window)
    }

    private static let gibibyte = 1_073_741_824.0

    private func name(of pressure: MemoryPressure) -> String {
        switch pressure {
        case .normal: "normal"
        case .high: "high"
        case .critical: "critical"
        }
    }

    private func memory(_ bytes: Double) -> String { ByteText.memory(bytes, in: voice).text }

    private func storage(_ bytes: Double) -> String {
        ByteText.storage(bytes, decimals: bytes < 9.95e9 && bytes.remainder(dividingBy: 1e9) != 0 ? 1 : 0).text
    }

    private func duration(_ window: TimeInterval) -> String {
        Duration.seconds(window).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }

    private func within(_ window: TimeInterval) -> String {
        window == 3600 ? "an hour" : duration(window)
    }

    /// To follow "the last".
    private func period(_ window: TimeInterval) -> String {
        window == 3600 ? "hour" : duration(window)
    }
}
