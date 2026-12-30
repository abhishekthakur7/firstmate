import Foundation

public protocol HistoryStore: Sendable {
    func record(_ sample: ReadingSample) async
    /// The samples taken since `date` that the store still has.
    ///
    /// Samples over a long time are thinned to a few hundred, each standing for a slot of time. One whose
    /// slot began before `date` is left out. They are oldest first.
    ///
    /// A read that follows an unreadable one may succeed and find less than was saved, so whoever reads several
    /// times for one answer has to count them all as unreadable when one is.
    func samples(of reading: ReadingID, since date: Date) async -> Excerpt<ReadingSample>
}
