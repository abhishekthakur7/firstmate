import FirstMateReadings
import Foundation
import Synchronization

/// Keeps `nettop` running and reports the latest traffic counters it printed. Unlike First Mate, `nettop` is
/// allowed to see the connections of every user.
final class TrafficObserver {
    private final class SharedParser: Sendable {
        let state = Mutex(NettopParser())
    }

    private static let silenceTimeout = Duration.seconds(10)
    private static let relaunchDelay = Duration.seconds(10)

    private let clock = SuspendingClock()
    private var tool: Process?
    /// Never written to, but `nettop` ends when its input is closed.
    private var input: Pipe?
    private var parser = SharedParser()
    private var launches = 0
    private var launchedAt: SuspendingClock.Instant?
    private var latest: (date: Date, seenAt: SuspendingClock.Instant)?

    /// `nil` while the tool is starting or not answering.
    func latestTraffic() -> ProcessTraffic? {
        let table = parser.state.withLock { $0.latestTable(at: .now) }
        if let table, table.date != latest?.date { latest = (table.date, clock.now) }

        let lastActivity = [latest?.seenAt, launchedAt].compactMap(\.self).max()
        let isSilent = lastActivity.map { clock.now - $0 > Self.silenceTimeout } ?? true
        if tool?.isRunning != true || isSilent {
            restart()
            return nil
        }
        return table.map { ProcessTraffic(observer: launches, date: $0.date, counters: $0.counters) }
    }

    private func restart() {
        if let launchedAt, clock.now - launchedAt < Self.relaunchDelay { return }
        if tool?.isRunning == true { tool?.terminate() }
        launches += 1
        launchedAt = clock.now
        latest = nil

        let parser = SharedParser()
        let input = Pipe()
        let output = Pipe()
        let tool = Process()
        // `nettop` buffers its output unless it writes to a terminal, and keeps a core fully busy once that
        // terminal is gone. `script` provides the terminal, and ends `nettop` when First Mate ends for any
        // reason, a crash included.
        tool.executableURL = URL(filePath: "/usr/bin/script")
        tool.arguments = ["-q", "/dev/null", "/usr/bin/nettop"] + [
            "-P", "-L", "0", "-s", "2", "-x", "-n", "-t", "external", "-J", "bytes_in,bytes_out",
        ]
        tool.standardInput = input
        tool.standardOutput = output
        tool.standardError = FileHandle.nullDevice
        output.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if data.isEmpty {
                handle.readabilityHandler = nil
            } else {
                parser.state.withLock { $0.append(data, at: .now) }
            }
        }
        self.parser = parser
        self.input = input
        self.tool = tool
        try? tool.run()
    }
}
