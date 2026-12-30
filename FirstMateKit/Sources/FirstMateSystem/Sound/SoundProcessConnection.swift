import Darwin
import FirstMateReadings
import Foundation
import Synchronization

/// First Mate's side of one run of the audio process. An answer that takes too long ends the process, because
/// apps stay silent for as long as a frozen process holds their taps.
final class SoundProcessConnection {
    private final class Inbox: Sendable {
        struct Contents {
            var data = Data()
            var hasEnded = false
            var reader: CheckedContinuation<Data?, Never>?
        }

        let contents = Mutex(Contents())

        /// `nil` once the process has ended.
        nonisolated(nonsending) func nextLine() async -> Data? {
            await withCheckedContinuation { reader in
                contents.withLock { $0.reader = reader }
                deliver()
            }
        }

        func receive(_ data: Data) {
            contents.withLock { contents in
                contents.data += data
                contents.hasEnded = contents.hasEnded || data.isEmpty
            }
            deliver()
        }

        private func deliver() {
            contents.withLock { contents in
                guard let reader = contents.reader else { return }
                if let end = contents.data.firstIndex(of: UInt8(ascii: "\n")) {
                    reader.resume(returning: Data(contents.data[..<end]))
                    contents.data = Data(contents.data[contents.data.index(after: end)...])
                } else if contents.hasEnded {
                    reader.resume(returning: nil)
                } else {
                    return
                }
                contents.reader = nil
            }
        }
    }

    private static let answerTimeout = Duration.seconds(2)
    /// Taking over an app needs about a tenth of a second, and an answer covers every app taken over for it.
    private static let timeoutPerNewTap = Duration.milliseconds(500)
    /// Short enough for repeated timeouts to count as failures of the same period.
    private static let longestTimeout = Duration.seconds(10)
    private static let timeoutQueue = DispatchQueue(label: "dev.firstmate.sound-timeout", qos: .userInteractive)

    private let process = Process()
    private let input = Pipe()
    private let inbox = Inbox()
    /// The output of every app that was taken over by the last answer.
    private var tappedOutputs: [AppIdentity: String] = [:]

    var pid: Int32 { process.processIdentifier }

    init() throws {
        let output = Pipe()
        process.executableURL = SoundProcess.executable
        process.arguments = [SoundProcess.Mode.serve.rawValue]
        process.standardInput = input
        process.standardOutput = output
        // Writing to a process that has just ended would otherwise raise SIGPIPE and end First Mate as well.
        _ = fcntl(input.fileHandleForWriting.fileDescriptor, F_SETNOSIGPIPE, 1)
        output.fileHandleForReading.readabilityHandler = { [inbox] handle in
            let data = handle.availableData
            if data.isEmpty { handle.readabilityHandler = nil }
            inbox.receive(data)
        }
        try process.run()
    }

    /// `nil` if the process ended or took too long to answer. It cannot be used again after that.
    nonisolated(nonsending) func send(_ requests: [TapRequest]) async -> SoundReport? {
        guard let line = try? JSONEncoder().encode(requests) + Data("\n".utf8) else { return nil }
        let timeout = DispatchWorkItem { [pid] in kill(pid, SIGKILL) }
        let newTaps = requests.count { tappedOutputs[$0.app] != $0.output }
        let limit = min(Self.answerTimeout + Self.timeoutPerNewTap * newTaps, Self.longestTimeout)
        Self.timeoutQueue.asyncAfter(deadline: .now() + limit / .seconds(1), execute: timeout)
        defer { timeout.cancel() }
        try? input.fileHandleForWriting.write(contentsOf: line)
        guard
            let answer = await inbox.nextLine(),
            let report = try? JSONDecoder().decode(SoundReport.self, from: answer)
        else { return nil }
        tappedOutputs = requests.reduce(into: [:]) { outputs, request in
            if report.refused[request.app] == nil { outputs[request.app] = request.output }
        }
        return report
    }

    /// `SIGKILL` works even on a frozen process, and macOS removes its taps either way.
    func end() {
        if process.isRunning { kill(pid, SIGKILL) }
    }
}
