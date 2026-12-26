import FirstMateReadings
import os

/// Keeps exactly one tap per request. Any failure closes the tap, which gives the app its own sound back.
final class SoundEngine {
    private struct ActiveTap {
        let tap: AppTap
        /// When the tap was last running, or the app was last not playing.
        var lastResponsive: SuspendingClock.Instant
        /// When the app was last playing, or the tap was last not running.
        var lastNeeded: SuspendingClock.Instant
    }

    private struct Refusal {
        let output: String
        let retryAt: SuspendingClock.Instant
    }

    private enum Failure: Error {
        case notPermitted, stalled
    }

    /// Core Audio asks for sound every few milliseconds while an app plays.
    private static let stallTimeout = Duration.seconds(1)
    /// Long enough to keep the tap running between two songs.
    private static let idleTimeout = Duration.seconds(5)
    private static let retryDelay = Duration.seconds(5)
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "sound")

    private let clock = SuspendingClock()
    private var activeTaps: [AppIdentity: ActiveTap] = [:]
    private var refusals: [AppIdentity: Refusal] = [:]

    func carryOut(_ requests: [TapRequest]) -> SoundReport {
        let requested = Set(requests.map(\.app))
        for app in activeTaps.keys where !requested.contains(app) { end(app) }
        refusals = refusals.filter { requested.contains($0.key) }

        var report = SoundReport()
        for request in requests {
            if let refusal = refusals[request.app], refusal.output == request.output, clock.now < refusal.retryAt {
                report.refused.insert(request.app)
                continue
            }
            do {
                let active = try carryOut(request)
                activeTaps[request.app] = active
                refusals[request.app] = nil
                report.levels[request.app] = active.tap.takePeak()
            } catch {
                Self.log.error("Gave \(request.app.name, privacy: .public) its sound back: \(error, privacy: .public)")
                end(request.app)
                refusals[request.app] = Refusal(output: request.output, retryAt: clock.now + Self.retryDelay)
                report.refused.insert(request.app)
            }
        }
        return report
    }

    private func carryOut(_ request: TapRequest) throws -> ActiveTap {
        let now = clock.now
        guard var active = activeTaps[request.app], active.tap.output == request.output else {
            guard AudioPermission.stateInThisProcess == .granted else { throw Failure.notPermitted }
            // The tap for the previous output closes only once the new one runs. Otherwise the app would play
            // at full volume in between.
            let previous = activeTaps[request.app]?.tap
            defer { previous?.close() }
            return ActiveTap(tap: try AppTap(request), lastResponsive: now, lastNeeded: now)
        }
        try active.tap.update(to: request)
        let isRunning = active.tap.hasRenderedSinceLastCheck()
        if isRunning || !request.isPlaying { active.lastResponsive = now }
        if request.isPlaying || !isRunning { active.lastNeeded = now }
        if now - active.lastResponsive > Self.stallTimeout { throw Failure.stalled }
        if now - active.lastNeeded > Self.idleTimeout {
            try active.tap.returnToStandby()
            active.lastNeeded = now
        }
        return active
    }

    private func end(_ app: AppIdentity) {
        activeTaps.removeValue(forKey: app)?.tap.close()
    }
}
