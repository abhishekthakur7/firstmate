import Foundation

/// Readings are added up in slots, which keeps an hour of them small and evens out short bursts.
struct UsageWindow: Sendable {
    private struct Slot {
        let start: Date
        var covered: TimeInterval = 0
        /// Figures multiplied by the seconds they stood for.
        var totals: [AppIdentity: Double] = [:]
    }

    private static let slotCount = 60.0
    /// As a share of the window. The rest may be gaps, such as sleep.
    private static let minimumCoverage = 0.9
    /// An app's first minutes, as a share of the window, do not count as growth: every app takes memory as
    /// it opens.
    private static let settlingShare = 1.0 / 12

    /// A change keeps the slots collected so far.
    var span: TimeInterval
    private var finished: [Slot] = []
    private var current: Slot?
    private var latest: Date?
    /// When each app was first seen, for apps present in every slot since.
    private var presentSince: [AppIdentity: Date] = [:]

    init(span: TimeInterval) {
        self.span = span
    }

    /// How long an app must have been running before its growth counts.
    static func requiredPresence(for span: TimeInterval) -> TimeInterval { span * (1 + settlingShare) }

    /// Returns whether a slot was finished. `sums`, `averages` and `growth` change only then.
    ///
    /// - Parameter longestStep: The longest time one figure may stand for. Anything beyond it is a gap.
    mutating func add(_ figures: [AppIdentity: Double], at date: Date, longestStep: TimeInterval) -> Bool {
        if let latest, date < latest { self = UsageWindow(span: span) }
        guard date != latest else { return false }
        let elapsed = latest.map { min(date.timeIntervalSince($0), longestStep) } ?? 0
        latest = date

        let start = Date(timeIntervalSinceReferenceDate:
            (date.timeIntervalSinceReferenceDate / slotLength).rounded(.down) * slotLength)
        var isFinished = false
        if let current, current.start != start {
            finish(current, at: date)
            isFinished = true
        }
        var slot = current.flatMap { $0.start == start ? $0 : nil } ?? Slot(start: start)
        // Leaves `slot` the only owner of its totals, so they are changed in place and not copied.
        current = nil
        slot.covered += elapsed
        for (app, figure) in figures where figure != 0 { slot.totals[app, default: 0] += figure * elapsed }
        current = slot
        return isFinished
    }

    private mutating func finish(_ slot: Slot, at date: Date) {
        finished.append(slot)
        let oldest = date.addingTimeInterval(-span)
        finished.removeAll { $0.start < oldest }
        presentSince = slot.totals.mapValues { _ in slot.start }.merging(presentSince) { _, earlier in earlier }
            .filter { slot.totals[$0.key] != nil }
    }

    /// How much time the finished slots account for.
    var covered: TimeInterval { finished.reduce(0) { $0 + $1.covered } }

    /// Figures added up over time, so that bytes per second become bytes.
    var sums: [AppIdentity: Double] {
        finished.reduce(into: [:]) { $0.merge($1.totals, uniquingKeysWith: +) }
    }

    /// `nil` until enough of the window is covered.
    var averages: [AppIdentity: Double]? {
        guard let covered = fullCoverage else { return nil }
        return sums.mapValues { $0 / covered }
    }

    /// How much each app's figure rose from the first slot to the last, and its level in the last. Leaves
    /// out apps that have not been running for `requiredPresence`.
    var growth: [AppIdentity: (rise: Double, level: Double)]? {
        guard fullCoverage != nil,
              let first = finished.first(where: { $0.covered > 0 }), let last = finished.last, last.covered > 0
        else { return nil }
        return last.totals.reduce(into: [:]) { growth, entry in
            guard let initial = first.totals[entry.key], let since = presentSince[entry.key],
                  last.start.timeIntervalSince(since) >= Self.requiredPresence(for: span) - 2 * slotLength
            else { return }
            let level = entry.value / last.covered
            growth[entry.key] = (level - initial / first.covered, level)
        }
    }

    private var slotLength: TimeInterval { span / Self.slotCount }

    private var fullCoverage: TimeInterval? {
        let covered = covered
        return covered >= span * Self.minimumCoverage ? covered : nil
    }
}
