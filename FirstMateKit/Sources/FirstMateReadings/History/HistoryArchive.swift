import Foundation

public protocol HistoryArchive: HistoryStore {
    var folder: URL { get }
    /// Deletes everything older than the new retention. `off` deletes all of it.
    func setRetention(_ retention: HistoryRetention) async
    /// Recording continues.
    func clear() async
    func bytesUsed() async -> Int
}
