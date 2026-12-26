import FirstMateReadings
import Foundation

/// Parses the output of `nettop` as it arrives: a heading, then a row such as `Mail Helper.62321,8912,1401,`
/// for each process, repeated for every sample.
struct NettopParser {
    struct Table {
        let date: Date
        var counters: [Int32: NetworkBytes] = [:]
    }

    /// Nothing marks the end of a table, but `nettop` prints each one in a single burst.
    private static let pauseAfterTable: TimeInterval = 0.1

    private var finished: Table?
    private var current: Table?
    private var lastAppend = Date.distantPast
    private var unfinishedLine = Data()

    mutating func append(_ data: Data, at date: Date) {
        lastAppend = date
        unfinishedLine += data
        while let end = unfinishedLine.firstIndex(of: UInt8(ascii: "\n")) {
            parse(String(decoding: unfinishedLine[..<end], as: UTF8.self), at: date)
            unfinishedLine = Data(unfinishedLine[unfinishedLine.index(after: end)...])
        }
    }

    func latestTable(at date: Date) -> Table? {
        date.timeIntervalSince(lastAppend) >= Self.pauseAfterTable ? current ?? finished : finished
    }

    private mutating func parse(_ line: String, at date: Date) {
        if line.hasPrefix(",bytes_in,bytes_out") {
            finished = current
            current = Table(date: date)
            return
        }
        // Counted from the end, because a process name may contain commas and full stops.
        let fields = line.split(separator: ",", omittingEmptySubsequences: false).dropLast()
        guard
            fields.count >= 3,
            let sent = UInt64(fields[fields.endIndex - 1]),
            let received = UInt64(fields[fields.endIndex - 2]),
            let pid = fields[fields.endIndex - 3].split(separator: ".").last.flatMap({ Int32($0) })
        else { return }
        current?.counters[pid] = NetworkBytes(received: received, sent: sent)
    }
}
