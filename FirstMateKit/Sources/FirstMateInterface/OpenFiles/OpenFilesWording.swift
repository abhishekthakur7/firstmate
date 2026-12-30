import FirstMateDesign
import FirstMateReadings
import Foundation

struct OpenFilesWording {
    static let menuTitle = "Show Open Files and Ports…"

    let voice: Voice

    // MARK: Dialog

    func lookingTitle(for target: ActionTarget) -> String {
        voice.pick(
            plain: "Looking at what \(target.name) has open…",
            terse: "Looking up open files and ports of \(target.name)…"
        )
    }

    func title(for report: OpenFilesReport, on target: ActionTarget) -> String {
        if report.hasEnded { return "\(target.name) has already ended." }
        if report.entries.isEmpty { return "First Mate can’t see what \(target.name) has open." }
        return voice.pick(plain: "What \(target.name) has open", terse: "Open files and ports of \(target.name)")
    }

    func message(for report: OpenFilesReport) -> String {
        if report.hasEnded { return "There is nothing left to look at." }
        if report.entries.isEmpty {
            return voice.pick(
                plain: "It belongs to the system or to another user, or is protected, and macOS keeps what it has open "
                    + "to itself.",
                terse: "It belongs to the system or to another user, or macOS protects it. macOS does not say what "
                    + "such processes have open."
            )
        }
        let files = report.entries.map(\.files)
        let summary = summary(
            paths: files.reduce(0) { $0 + $1.paths.count }, sockets: files.reduce(0) { $0 + $1.socketCount }
        )
        let time = report.date.formatted(date: .omitted, time: .standard)
        let whole = voice.pick(plain: "It had \(summary) open at \(time).", terse: "As of \(time): \(summary).")
        return [whole, withheld(report.withheldCount)].compactMap(\.self).joined(separator: " ")
    }

    private func withheld(_ count: Int) -> String? {
        guard count > 0 else { return nil }
        let processes = count == 1 ? "1 process" : "\(count) processes"
        return voice.pick(
            plain: "\(processes) \(count == 1 ? "is" : "are") missing here, because macOS keeps what "
                + "\(count == 1 ? "it has" : "they have") open to itself. It does so for processes that belong to the "
                + "system or to another user, or that it protects.",
            terse: "Without \(processes) of the system or another user, or protected by macOS."
        )
    }

    // MARK: List

    func summary(of files: OpenFiles) -> String {
        summary(paths: files.paths.count, sockets: files.socketCount)
    }

    private func summary(paths: Int, sockets: Int) -> String {
        let files = paths == 0 ? nil : paths == 1 ? "1 file" : "\(paths.formatted()) files"
        let socket = voice.pick(plain: "port", terse: "socket")
        let network = sockets == 0 ? nil : sockets == 1 ? "1 \(socket)" : "\(sockets.formatted()) \(socket)s"
        let parts = [files, network].compactMap(\.self)
        return parts.isEmpty ? "no files or ports" : parts.joined(separator: voice.pick(plain: " and ", terse: ", "))
    }

    func note(forOthers count: Int) -> String? {
        guard count > 0 else { return nil }
        return voice.pick(
            plain: "And \(count.formatted()) inner \(count == 1 ? "channel" : "channels"), such as pipes",
            terse: "\(count.formatted()) other \(count == 1 ? "descriptor" : "descriptors") (pipes, queues, local sockets)"
        )
    }

    func title(of socket: NetworkSocket) -> String {
        switch socket.purpose {
        case .listening(let port, _):
            (socket.transport == .tcp ? "Listening on port " : "Receiving on port ") + String(port)
        case .connected(let remote): "Connected to \(remote)"
        case .connecting(let remote): "Connecting to \(remote)"
        case .closing(let remote): "Closing the connection to \(remote)"
        }
    }

    func detail(of group: OpenFiles.SocketGroup) -> String {
        let transport = group.socket.transport == .tcp ? "TCP" : "UDP"
        let count = group.count > 1 ? "\(group.count) connections" : nil
        let details: [String?] = switch group.socket.purpose {
        case .listening(_, .thisMac):
            [voice.pick(plain: "Only programs on this Mac can reach it", terse: "This Mac only")]
        case .listening(_, .anyDevice):
            [voice.pick(plain: "Other devices on your network may reach it", terse: "All addresses")]
        case .listening(_, .address(let address)):
            [voice.pick(plain: "Can be reached at \(address)", terse: address)]
        case .connected(let remote), .connecting(let remote), .closing(let remote):
            [remote.isOnThisMac ? voice.pick(plain: "A program on this Mac", terse: "This Mac") : nil, count]
        }
        return ([transport] + details).compactMap(\.self).joined(separator: " · ")
    }
}
