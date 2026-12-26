import Foundation

public protocol HistoryStore: Sendable {
    func record(_ sample: ReadingSample) async
    /// The samples taken since `date` that the store still has, oldest first.
    ///
    /// Samples over a long time are thinned to a few hundred, each standing for a slot of time. One whose
    /// slot began before `date` is left out.
    func samples(of reading: ReadingID, since date: Date) async -> [ReadingSample]
}
