import Foundation

/// A level that counts as held once the half-minute average reaches `enter`, until it drops below `leave`. The gap
/// keeps use that hovers around one figure from changing the verdict with every reading.
struct HeldLevel {
    let enter: Double
    let leave: Double

    /// Judged from the samples alone, so that every view that asks gets the same answer. An average that has stayed
    /// between the two for as long as the samples go back does not count as held.
    func isHeld(in samples: [ReadingSample], by value: (ReadingSample) -> Double?) -> Bool {
        var total = 0.0, count = 0.0, start = samples.endIndex
        for end in samples.indices.reversed() {
            while start > 0, samples[start - 1].date > samples[end].date.addingTimeInterval(-30) {
                start -= 1
                guard let value = value(samples[start]) else { continue }
                total += value * Double(samples[start].count)
                count += Double(samples[start].count)
            }
            // The first samples do not have half a minute behind them, so a short burst there would count.
            guard start > 0 || end == samples.endIndex - 1 else { return false }
            if count > 0 {
                let average = total / count
                if average >= enter { return true }
                if average < leave { return false }
            }
            if let value = value(samples[end]) {
                total -= value * Double(samples[end].count)
                count -= Double(samples[end].count)
            }
        }
        return false
    }

    func isHeld(by series: SeriesID, in samples: [ReadingSample]) -> Bool {
        isHeld(in: samples) { $0.series[series] }
    }

    /// The app using the most now, of those that hold the level. macOS is passed over, as in `AppRanking.leader`.
    func leader(in samples: [ReadingSample]) -> AppIdentity? {
        AppRanking(of: samples.latestHalfMinute()).entries
            .prefix { $0.average >= leave }
            .first { entry in
                entry.app != .macOS && isHeld(in: samples) { $0.figuresByApp[entry.app] ?? 0 }
            }?.app
    }
}
