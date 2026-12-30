import Darwin
import FirstMateReadings
import Foundation

/// The separate process that holds the audio taps. When it ends, macOS removes the taps and every app has its
/// own sound back, so it exits on any error instead of recovering.
public enum SoundProcess {
    enum Mode: String {
        case serve, permission
    }

    static let executable = Bundle.main.bundleURL.appending(path: "Contents/Helpers/FirstMateSound")

    /// Seconds. First Mate always sends requests more often than this while the process runs.
    private static let requestTimeout: UInt32 = 6
    /// Seconds. Longer than First Mate waits for any answer, so that a slow one is ended by First Mate.
    private static let answerTimeout: UInt32 = 12

    public static func run() -> Never {
        switch CommandLine.arguments.dropFirst().first.flatMap(Mode.init) {
        case .serve: serve()
        case .permission: exit(AudioPermission.stateInThisProcess.exitStatus)
        case nil: exit(EX_USAGE)
        }
    }

    /// Reads one JSON list of `TapRequest` per line and answers each with a `SoundReport` on one line, until
    /// standard input closes.
    private static func serve() -> Never {
        let engine = SoundEngine()
        // The alarm ends this process even when it hangs inside Core Audio, or when First Mate is frozen.
        alarm(requestTimeout)
        while let line = readLine() {
            alarm(answerTimeout)
            guard
                let requests = try? JSONDecoder().decode([TapRequest].self, from: Data(line.utf8)),
                let answer = try? JSONEncoder().encode(engine.carryOut(requests))
            else { exit(EX_DATAERR) }
            FileHandle.standardOutput.write(answer + Data("\n".utf8))
            alarm(requestTimeout)
        }
        exit(EX_OK)
    }
}

extension PermissionState {
    var exitStatus: Int32 {
        switch self {
        case .granted: 0
        case .notAsked: 1
        case .refused: 2
        }
    }

    init(exitStatus: Int32) {
        self = switch exitStatus {
        case 0: .granted
        case 1: .notAsked
        default: .refused
        }
    }
}
