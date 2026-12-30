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
        case .lowDiskSpace:
            voice.pick(plain: "Your startup disk is nearly full", terse: "Startup disk is nearly full")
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
        case .heavyWriting:
            return voice.pick(
                plain: "Open First Mate to see whether it is still going.",
                terse: "Your limit is \(storage(alert.limit)) in \(within(alert.window))."
            )
        case .heavyTraffic:
            return voice.pick(
                plain: "That is downloads and uploads together. Open First Mate to see whether it is still going.",
                terse: "Downloads and uploads together. "
                    + "Your limit is \(storage(alert.limit)) in \(within(alert.window))."
            )
        case .lowDiskSpace(let free, let total):
            return "Only \(storage(free)) of \(storage(total)) is free. Emptying the Trash is a quick first step."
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
                terse: "\(app.name) kept the CPU busy for \(duration(alert.window))"
            )
        case .growingMemory(let app, let growth, _):
            return voice.pick(
                plain: "\(app.name) grew by \(memory(growth)) in \(within(alert.window)).",
                terse: "\(app.name) grew by \(memory(growth)) in \(within(alert.window))"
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
                terse: "\(app.name) wrote \(storage(bytes)) in \(within(alert.window))"
            )
        case .heavyTraffic(let app, let bytes):
            return voice.pick(
                plain: "\(app.name) moved \(storage(bytes)) in \(within(alert.window)).",
                terse: "\(app.name) transferred \(storage(bytes)) in \(within(alert.window))"
            )
        case .lowDiskSpace(let free, _):
            return voice.pick(
                plain: "The startup disk was down to \(storage(free)).",
                terse: "Startup disk down to \(storage(free))"
            )
        }
    }

    func emptyTitle(_ reason: EmptyAlertLog) -> String {
        switch reason {
        case .unreadable:
            voice.pick(plain: "First Mate can’t read its saved alerts.", terse: "Saved alerts unreadable")
        case .alertsOff: voice.pick(plain: "All alerts are off.", terse: "All alerts are off")
        case .historyOff, .nothingKept: voice.pick(plain: "No alerts to show.", terse: "No alerts to show")
        }
    }

    func emptyDetail(_ reason: EmptyAlertLog) -> String {
        switch reason {
        case .unreadable: "They are kept with the history, which could not be read. First Mate will try again."
        case .alertsOff: "You can turn on the ones you want in Settings."
        case .historyOff: "\(logNote(keeping: .off)) You can turn it on in Settings."
        case .nothingKept(let retention): logNote(keeping: retention)
        }
    }

    /// For the button that leads from the newest alerts to the whole list.
    func showAll(_ count: Int, shown: Int) -> String {
        count > shown ? "All \(count) alerts" : "All alerts"
    }

    // MARK: Alerts page

    var pageSubtitle: String {
        voice.pick(plain: "What First Mate has noticed", terse: "Alert history")
    }

    var logTitle: String { "All alerts" }

    /// For a list that holds only the alerts not saved yet, because the saved ones could not be read.
    var unreadableLogNote: String { "First Mate can’t read its saved alerts, and will try again." }

    func logNote(keeping retention: HistoryRetention) -> String {
        retention == .off
            ? "Alerts are kept only until First Mate quits while history is off."
            : "Alerts are kept for \(retention.name), unless you clear the history."
    }

    var openSettings: String { "Open Settings" }

    var snoozesTitle: String { "Silenced alerts" }

    var snoozesNote: String { "Not Today silences one kind of alert for one app until midnight." }

    func snoozeTitle(_ snooze: AlertSnoozes.Snooze) -> String {
        "“\(ruleTitle(snooze.kind))” alerts for \(snooze.app.name)"
    }

    var snoozeEnd: String { "Until midnight" }

    var undoSnooze: String { voice.pick(plain: "Alert me again", terse: "Undo") }

    // MARK: Settings

    var settingsNote: String {
        voice.pick(
            plain: "You get one notification per problem. \(snoozesNote)",
            terse: "First Mate mentions a problem once, then stays quiet about it until it clears. \(snoozesNote)"
        )
    }

    func ruleTitle(_ kind: AlertKind) -> String {
        switch kind {
        case .busyProcessor: "Busy processor"
        case .growingMemory: "Growing memory"
        case .memoryPressure: voice.pick(plain: "Memory nearly full", terse: "Memory pressure")
        case .heavyWriting: voice.pick(plain: "Heavy writing", terse: "Heavy disk writes")
        case .lowDiskSpace: voice.pick(plain: "Startup disk nearly full", terse: "Low disk space")
        case .heavyTraffic: voice.pick(plain: "Heavy traffic", terse: "Heavy network use")
        }
    }

    func ruleNote(_ rule: AlertRule) -> String {
        switch rule.kind {
        case .busyProcessor: "An app averages more than the limit for \(duration(rule.window))."
        case .growingMemory: "An app’s memory grows by more than the limit."
        case .memoryPressure: "The Mac itself runs short."
        case .heavyWriting: "An app writes more than the limit."
        case .lowDiskSpace: "Free space on the startup disk drops below the limit."
        case .heavyTraffic: "An app transfers more than the limit."
        }
    }

    /// The words around a rule's limit and window. `middle` is nil when the user is not offered a window.
    func sentence(for kind: AlertKind) -> (opening: String, middle: String?) {
        switch kind {
        case .busyProcessor: ("Tell me when an app averages more than", "of a core for")
        case .growingMemory: ("Tell me when an app grows by", "within")
        case .memoryPressure: ("Tell me when memory pressure becomes", nil)
        case .heavyWriting: ("Tell me when an app writes more than", "within")
        case .lowDiskSpace: ("Tell me when free space on the startup disk drops below", nil)
        case .heavyTraffic: ("Tell me when an app moves more than", "over the network within")
        }
    }

    func limit(_ limit: Double, for kind: AlertKind) -> String {
        switch kind {
        case .busyProcessor: limit.wholePercent
        case .growingMemory: ByteText.memory(limit, decimals: limit < Self.gibibyte ? 1 : 0).text
        case .memoryPressure: name(of: MemoryPressure(rawValue: Int(limit)) ?? .critical)
        case .heavyWriting, .lowDiskSpace, .heavyTraffic: storage(limit)
        }
    }

    /// For places where the limit stands alone, without the sentence that says what it applies to.
    func limitLabel(_ rule: AlertRule) -> String {
        let limit = limit(rule.limit, for: rule.kind)
        return switch rule.kind {
        case .busyProcessor: "\(limit) CPU"
        case .growingMemory, .heavyWriting, .heavyTraffic: "\(limit) in \(within(rule.window))"
        case .memoryPressure: limit.capitalized
        case .lowDiskSpace: "\(limit) free"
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
