import Foundation

/// Judges whether the system clock is right enough to decide what is old. A clock can be wrong at launch and corrected
/// a minute later, or be moved by the user, so it is trusted only after it has kept pace with elapsed time for a while.
struct ClockTrust {
    /// How far the clock may stray from elapsed time, which allows for the small corrections macOS makes.
    static let tolerance: TimeInterval = 60
    private static let settlingTime: Duration = .seconds(600)
    /// A wrong clock can also be steady. Deleted history is gone for good, so a clock that has been contradicted has
    /// to prove itself for much longer.
    private static let settlingTimeOnceContradicted: Duration = .seconds(6 * 3600)

    private var steadyTime: Duration = .zero
    /// Whether the clock jumped, or history was saved at a date it has not reached.
    private var isContradicted = false
    private var paceStart: (date: Date, instant: ContinuousClock.Instant)?
    /// Set while dates are out of step with the pace, until they are back in step or the pace starts again.
    private var outOfStepSince: ContinuousClock.Instant?
    private var latest: Date?
    /// The newest date known from before the clock came into doubt.
    private var lastTrusted: Date?

    var isSettled: Bool { outOfStepSince == nil && hasKeptPace }

    private var hasKeptPace: Bool {
        steadyTime >= (isContradicted ? Self.settlingTimeOnceContradicted : Self.settlingTime)
    }

    mutating func note(_ date: Date, at instant: ContinuousClock.Instant) {
        guard let paceStart, let latest else { return startPace(at: date, instant) }
        let elapsed = instant - paceStart.instant
        if abs(date.timeIntervalSince(paceStart.date) - elapsed / .seconds(1)) <= Self.tolerance {
            steadyTime = elapsed
            outOfStepSince = nil
            self.latest = date
            return
        }
        guard let outOfStepSince else {
            lastTrusted = hasKeptPace ? latest : min(lastTrusted ?? latest, latest)
            outOfStepSince = instant
            return
        }
        // Readings that began before the Mac slept are recorded as it wakes, under their old date. Only dates that
        // stay out of step show that the clock itself has moved.
        if instant - outOfStepSince >= .seconds(Self.tolerance) {
            isContradicted = true
            startPace(at: date, instant)
        }
    }

    private mutating func startPace(at date: Date, _ instant: ContinuousClock.Instant) {
        paceStart = (date, instant)
        steadyTime = .zero
        outOfStepSince = nil
        latest = date
    }

    mutating func noteSaved(_ date: Date, now: Date) {
        if date.timeIntervalSince(now) > Self.tolerance { isContradicted = true }
        lastTrusted = min(lastTrusted ?? date, date)
    }

    /// While the clock is in doubt, a date that the true time has most likely passed. History is then deleted too
    /// late rather than too early.
    func safeDate(for now: Date) -> Date {
        isSettled ? now : min(now, lastTrusted ?? now)
    }
}
