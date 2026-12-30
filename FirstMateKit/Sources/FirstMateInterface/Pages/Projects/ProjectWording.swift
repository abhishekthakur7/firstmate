import FirstMateDesign
import FirstMateReadings
import Foundation

struct ProjectWording {
    let voice: Voice

    var subtitle: String {
        voice.pick(plain: "Dev servers running on this Mac", terse: "Development servers running on this Mac")
    }

    var emptyTitle: String { voice.pick(plain: "No dev servers running.", terse: "No dev servers running") }

    var emptyDetail: String {
        voice.pick(
            plain: """
                Start one from a terminal or your editor and it will show up here, sorted by project folder. \
                Servers inside containers are not listed.
                """,
            terse: """
                Start one from a terminal and it shows up here, grouped by project folder. \
                Servers inside containers are not listed.
                """
        )
    }

    // MARK: Figures

    func memory(_ figures: MeasuredValue<MemoryFigures>) -> String {
        figures.text { ByteText.memory($0.footprint, decimals: 2).text }
    }

    /// Nil for a server that is too new to have a figure.
    private func processor(_ figures: MeasuredValue<CPUFigures>) -> String? {
        guard figures.value != nil else { return nil }
        // One decimal in both voices, because most servers use less than a whole percent.
        return figures.text { $0.percent.percent(decimals: 1) } + voice.pick(plain: " of a core", terse: " CPU")
    }

    func ports(_ ports: [UInt16]) -> String {
        ports.prefix(2).map { ":" + String($0) }.joined(separator: " ") + (ports.count > 2 ? " +\(ports.count - 2)" : "")
    }

    func summary(of projects: [ProjectStatus]) -> String {
        let total = memory(.total(of: projects.map(\.memory)))
        let servers = serverCount(projects.reduce(0) { $0 + $1.servers.count })
        let places = projects.count == 1 ? "1 project" : "\(projects.count) projects"
        return voice.pick(
            plain: """
                \(total) of memory in total. It also counts toward the app that started each server. \
                Servers inside containers are not listed.
                """,
            terse: """
                \(servers) in \(places), using \(total), which also counts toward the app that started each. \
                Servers inside containers are not listed.
                """
        )
    }

    // MARK: Rows

    func detail(of status: ProjectStatus) -> String {
        ["\(serverCount(status.servers.count)) in \(status.project.folder.abbreviatingHome)", processor(status.processor)]
            .compactMap(\.self)
            .joined(separator: ", ")
    }

    func detail(of status: ServerStatus, now: Date) -> String {
        let pid = String(status.id.pid)
        let figures = [
            "up " + elapsed(from: status.id.startedAt, to: now),
            processor(status.processor),
            idleness(of: status, now: now),
            status.subfolder.map { "in " + $0 },
        ]
        .compactMap(\.self)
        // On a single line the end may be cut off, so what matters least comes last.
        return switch voice {
        case .plain: (figures + ["pid " + pid]).joined(separator: ", ")
        case .terse: (["PID " + pid] + figures).joined(separator: ", ")
        }
    }

    func shortDetail(of status: ServerStatus, now: Date) -> String {
        guard case .idle(let since, let isExact) = status.activity else {
            let processor = processor(status.processor)
            return [voice == .terse ? status.server.kind : nil, processor].compactMap(\.self).joined(separator: ", ")
        }
        return switch voice {
        case .plain: (isExact ? "Idle for " : "Idle at least ") + elapsed(from: since, to: now)
        case .terse: "\(status.server.kind), idle \(isExact ? "" : ">")\(elapsed(from: since, to: now, width: .abbreviated))"
        }
    }

    func status(of project: ProjectStatus) -> ProjectList.Status? {
        project.isIdle.map { $0 ? .init("Idle", tone: .idle) : .init("Working", tone: .working) }
    }

    private func idleness(of status: ServerStatus, now: Date) -> String? {
        guard case .idle(let since, let isExact) = status.activity else { return nil }
        return (isExact ? "idle for " : "idle at least ") + elapsed(from: since, to: now)
    }

    private func elapsed(
        from start: Date,
        to end: Date,
        width: Duration.UnitsFormatStyle.UnitWidth = .wide
    ) -> String {
        let seconds = max(0, end.timeIntervalSince(start))
        if seconds < 60 { return "less than a minute" }
        // Up to two days in hours, because "25 hours" says more than "1 day".
        let units: Set<Duration.UnitsFormatStyle.Unit> = seconds < 48 * 3600 ? [.hours, .minutes] : [.days]
        return Duration.seconds(seconds)
            .formatted(.units(allowed: units, width: width, maximumUnitCount: 1, fractionalPart: .hide(rounded: .down)))
    }

    // MARK: Opening

    func opening(for projects: [ProjectStatus]) -> Opening {
        let servers = projects.flatMap(\.servers)
        let number = spelledOut(servers.count)
        return (
            servers.count == 1 ? "One dev server is running." : "\(number) dev servers are running.",
            projects.count > 1
                ? "They belong to \(projects.count) projects."
                : "\(servers.count == 1 ? "It belongs" : "They all belong") to \(projects[0].project.name).",
            .steady
        )
    }

    func idleTitle(_ servers: [ServerStatus], scale: ContentScale) -> String {
        let isOne = servers.count == 1
        let number = spelledOut(servers.count)
        let plain = switch scale {
        case .full: isOne ? "One server is asleep on the job." : "\(number) servers are asleep on the job."
        case .compact: isOne ? "One server is idle." : "\(number) servers are idle."
        }
        return voice.pick(
            plain: plain,
            terse: isOne ? "1 dev server is sitting idle" : "\(servers.count) dev servers are sitting idle"
        )
    }

    func idleDetail(_ servers: [ServerStatus], scale: ContentScale) -> String {
        let frees = "Stopping \(servers.count == 1 ? "it" : "them") frees \(freed(by: servers))."
        guard scale == .full else { return frees }
        let pronoun = servers.count == 1 ? "It is" : "They are"
        return voice.pick(plain: "\(pronoun) running but hardly using the processor. \(frees)", terse: frees)
    }

    // MARK: Stopping

    func question(_ request: StopRequest) -> String {
        switch request.scope {
        case .server: "Stop \(request.servers.first?.server.name ?? "this server")?"
        case .project(let name): "Stop \(request.servers.count == 1 ? "the server" : "all servers") in \(name)?"
        case .idle: request.servers.count == 1 ? "Stop the idle server?" : "Stop \(servers(request)) that are idle?"
        }
    }

    /// For when every server has gone back to work or ended while the question was open.
    var nothingIdleTitle: String { "No server is idle any more" }
    var nothingIdleDetail: String { "They are working again or have ended, so there is nothing to stop." }

    func stopTitle(_ request: StopRequest) -> String {
        request.servers.count == 1
            ? "Stop Server"
            : "Stop \(voice.pick(plain: spelledOut(request.servers.count), terse: String(request.servers.count))) Servers"
    }

    func consequence(_ request: StopRequest) -> String {
        let extra = request.servers.reduce(0) { $0 + $1.server.processes.count - 1 }
        let stopsOnlyIdle = if case .idle = request.scope { true } else { false }
        let pronoun = request.servers.count == 1 ? "it" : "them"
        let sentences: [String?] = [
            voice.pick(plain: "That", terse: "This") + " frees \(freed(by: request.servers)).",
            extra == 0
                ? nil
                : "It also ends \(voice.processCount(extra)) \(request.servers.count == 1 ? "it" : "they") started.",
            "Unsaved data may be lost, and First Mate can’t start \(pronoun) again for you.",
            stopsOnlyIdle ? "All other servers keep running." : nil,
        ]
        return sentences.compactMap(\.self).joined(separator: " ")
    }

    private func servers(_ request: StopRequest) -> String {
        voice.pick(
            plain: "\(spelledOut(request.servers.count).lowercased()) servers",
            terse: "\(request.servers.count) dev servers"
        )
    }

    private func freed(by servers: [ServerStatus]) -> String {
        let ports = Set(servers.flatMap(\.server.ports)).sorted().map { String($0) }
        let memory = MeasuredValue.total(of: servers.map(\.memory))
        let named = switch ports.count {
        case 1: "port \(ports[0])"
        case ...4: "ports \(ports.formatted(.list(type: .and)))"
        default: "\(ports.count) ports"
        }
        return memory.value == nil ? named : "\(self.memory(memory)) and \(named)"
    }

    private func serverCount(_ count: Int) -> String {
        count == 1 ? "1 server" : "\(count) servers"
    }

    private func spelledOut(_ number: Int) -> String {
        let words = ["Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine"]
        return words.indices.contains(number) ? words[number] : String(number)
    }
}

extension String {
    var abbreviatingHome: String { (self as NSString).abbreviatingWithTildeInPath }
}
