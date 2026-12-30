import FirstMateReadings
import os

/// Keeps exactly one tap per request. Any failure closes the tap, which gives the app its own sound back.
final class SoundEngine {
    private struct ActiveTap {
        let tap: AppTap
        var watch: TapWatch
    }

    private struct Refusal {
        let output: String
        let reason: SoundRefusal
        let refusedAt: SuspendingClock.Instant

        func applies(to request: TapRequest, now: SuspendingClock.Instant) -> Bool {
            guard output == request.output else { return false }
            return switch reason {
            case .outputHasMicrophone: true
            case .failed: now - refusedAt < SoundEngine.retryDelay
            }
        }
    }

    private enum Failure: Error {
        case notPermitted, stalled
    }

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
            if let refusal = refusals[request.app], refusal.applies(to: request, now: clock.now) {
                report.refused[request.app] = refusal.reason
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
                let hasMicrophone = error as? TapPlayback.Failure == .outputHasMicrophone
                let reason: SoundRefusal = hasMicrophone ? .outputHasMicrophone : .failed
                refusals[request.app] = Refusal(output: request.output, reason: reason, refusedAt: clock.now)
                report.refused[request.app] = reason
            }
        }
        return report
    }

    private func carryOut(_ request: TapRequest) throws -> ActiveTap {
        guard var active = activeTaps[request.app], active.tap.output == request.output else {
            guard AudioPermission.stateInThisProcess == .granted else { throw Failure.notPermitted }
            // The tap for the previous output closes only once the new one runs. Otherwise the app would play
            // at full volume in between.
            let previous = activeTaps[request.app]?.tap
            defer { previous?.close() }
            let tap = try AppTap(request)
            // Making a tap takes a while, so its timeouts start only once it exists.
            return ActiveTap(tap: tap, watch: TapWatch(isPlaying: request.isPlaying, now: clock.now))
        }
        try active.tap.update(to: request)
        let isRunning = active.tap.hasRenderedSinceLastCheck()
        switch active.watch.check(isPlaying: request.isPlaying, isRunning: isRunning, now: clock.now) {
        case .healthy: break
        case .stalled: throw Failure.stalled
        case .idle: try active.tap.returnToStandby()
        }
        return active
    }

    private func end(_ app: AppIdentity) {
        activeTaps.removeValue(forKey: app)?.tap.close()
    }
}
