import Foundation

struct CPUTotal: RunningTotal {
    let time: TimeInterval
    /// Excludes what was counted while the children ran.
    let endedChildrenTime: TimeInterval
    let threads: Int?

    static let zero = CPUTotal(time: 0, endedChildrenTime: 0, threads: 0)

    func figures(since earlier: Self, over seconds: TimeInterval) -> CPUFigures? {
        guard time >= earlier.time else { return nil }
        // An ended child's time does not always reach its ancestor, so this can fall.
        let children = max(0, endedChildrenTime - earlier.endedChildrenTime)
        return CPUFigures(percent: (time - earlier.time + children) / seconds * 100, time: time, threads: threads)
    }
}
