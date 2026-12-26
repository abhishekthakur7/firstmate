import FirstMateReadings
import Observation
import os

/// Runs only when the user asks. First Mate makes no other network connection.
@Observable
final class UpdateCheck {
    enum State {
        case notAsked, checking, upToDate, failed
        case available(Release)
    }

    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "updates")

    let version: String
    private let releases: any ReleaseLookup
    private(set) var state = State.notAsked

    init(version: String, releases: any ReleaseLookup) {
        self.version = version
        self.releases = releases
    }

    func run() async {
        state = .checking
        do {
            let newest = try await releases.newestRelease()
            state = newest.isNewer(than: version) ? .available(newest) : .upToDate
        } catch {
            Self.log.error("Could not look up the newest release: \(error, privacy: .public)")
            state = .failed
        }
    }
}
