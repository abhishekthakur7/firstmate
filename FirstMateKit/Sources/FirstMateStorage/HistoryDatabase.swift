import FirstMateReadings
import Foundation

final class HistoryDatabase {
    private let connection: SQLiteConnection
    private let names: NameTable
    private static let formatVersion = 1
    private static let fileSuffixes = ["", "-wal", "-shm"]

    init(at file: URL) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        connection = try SQLiteConnection(at: file)
        // With these settings a write needs no disk flush. A power cut may lose the last few minutes of history
        // but cannot damage the file.
        try connection.execute("""
            PRAGMA journal_mode = WAL;
            PRAGMA synchronous = NORMAL;
            PRAGMA wal_autocheckpoint = 128;
            """)
        var version = 0
        try connection.run("PRAGMA user_version") { version = $0.integer(0) }
        // A new file has version 0.
        guard version == 0 || version == Self.formatVersion else {
            throw SQLiteConnection.Failure(code: 0, message: "Unknown format \(version)")
        }
        // Ordered by time first, so that a batch of new samples touches few pages.
        try connection.execute("""
            CREATE TABLE IF NOT EXISTS sample (
                detail INTEGER NOT NULL,
                slot INTEGER NOT NULL,
                reading INTEGER NOT NULL,
                content BLOB NOT NULL,
                PRIMARY KEY (detail, slot, reading)
            ) WITHOUT ROWID;
            CREATE TABLE IF NOT EXISTS alert (date INTEGER NOT NULL, content BLOB NOT NULL);
            PRAGMA user_version = \(Self.formatVersion);
            """)
        names = try NameTable(in: connection)
    }

    static func openOrReplaceIfDamaged(at file: URL, keepingCopyChangedSince date: Date) throws -> HistoryDatabase {
        do {
            return try HistoryDatabase(at: file)
        } catch let failure as SQLiteConnection.Failure where failure.isDamage {
            try setAside(file, keepingCopyChangedSince: date)
            return try HistoryDatabase(at: file)
        }
    }

    /// Keeps the damaged database in case it can be recovered. No connection to it may still be open, because closing
    /// one deletes the write-ahead log by name, which by then is the new database's.
    ///
    /// On a failing disk a replacement is soon damaged too, so an earlier copy, which holds more history, is kept
    /// instead if it changed since `date`.
    static func setAside(_ file: URL, keepingCopyChangedSince date: Date) throws {
        let aside = damagedFile(for: file)
        if let changed = lastChange(of: aside), changed >= date { return removeDatabase(at: file) }
        removeDatabase(at: aside)
        for suffix in fileSuffixes where FileManager.default.fileExists(atPath: file.path + suffix) {
            try FileManager.default.moveItem(atPath: file.path + suffix, toPath: aside.path + suffix)
        }
    }

    /// A damaged database set aside is history too, so it goes once its last change is older than the retention.
    static func removeDamaged(at file: URL, lastChangedBefore date: Date) {
        let aside = damagedFile(for: file)
        guard let changed = lastChange(of: aside), changed < date else { return }
        removeDatabase(at: aside)
    }

    private static func lastChange(of file: URL) -> Date? {
        let attributes = try? FileManager.default.attributesOfItem(atPath: file.path)
        return attributes?[.modificationDate] as? Date
    }

    private static func damagedFile(for file: URL) -> URL {
        file.deletingPathExtension().appendingPathExtension("damaged.sqlite")
    }

    static func remove(at file: URL) {
        removeDatabase(at: file)
        removeDatabase(at: damagedFile(for: file))
    }

    private static func removeDatabase(at file: URL) {
        for suffix in fileSuffixes {
            try? FileManager.default.removeItem(atPath: file.path + suffix)
        }
    }

    static func bytesUsed(at file: URL) -> Int {
        let paths = [file, damagedFile(for: file)].flatMap { [$0.path, $0.path + "-wal"] }
        return paths.reduce(0) { total, path in
            let attributes = try? FileManager.default.attributesOfItem(atPath: path)
            return total + (attributes?[.size] as? Int ?? 0)
        }
    }

    func insert(_ samples: [HistoryDetail: [ReadingSample]]) throws {
        do {
            try connection.transaction {
                for (detail, samples) in samples {
                    for sample in samples { try insert(sample, at: detail) }
                }
            }
        } catch {
            try? names.load()
            throw error
        }
    }

    private func insert(_ sample: ReadingSample, at detail: HistoryDetail) throws {
        let start = detail == .everyReading
            ? sample.date
            : SampleThinner.start(ofSlotAt: sample.date, length: detail.slot)
        try connection.run("INSERT OR REPLACE INTO sample VALUES (?, ?, ?, ?)", binding: [
            .integer(detail.rawValue),
            .integer(start.milliseconds),
            .integer(try names.id(of: sample.reading.rawValue)),
            .blob(try PackedSample.pack(sample, slotStart: start, names: names)),
        ])
    }

    /// Oldest first. Covers every reading if `reading` is `nil`.
    func samples(of reading: ReadingID? = nil, at detail: HistoryDetail, since date: Date) throws -> [ReadingSample] {
        let wantedID = try reading.map { try names.id(of: $0.rawValue) }
        var samples: [ReadingSample] = []
        try connection.run(
            "SELECT slot, reading, content FROM sample WHERE detail = ? AND slot >= ? ORDER BY slot",
            binding: [.integer(detail.rawValue), .integer(date.milliseconds)]
        ) { row in
            let id = row.integer(1)
            guard wantedID == nil || wantedID == id, let name = names.name(of: id) else { return }
            let sample = PackedSample.unpack(
                row.blob(2),
                reading: ReadingID(name),
                slotStart: Date(milliseconds: row.integer(0)),
                names: names
            )
            if let sample { samples.append(sample) }
        }
        return samples
    }

    func insert(_ alert: RaisedAlert) throws {
        let content = try JSONEncoder().encode(alert)
        try connection.run(
            "INSERT INTO alert VALUES (?, ?)",
            binding: [.integer(alert.date.milliseconds), .blob(Array(content))]
        )
    }

    /// Newest first.
    func alerts(since date: Date) throws -> [RaisedAlert] {
        var alerts: [RaisedAlert] = []
        try connection.run(
            "SELECT content FROM alert WHERE date > ? ORDER BY date DESC",
            binding: [.integer(date.milliseconds)]
        ) { row in
            if let alert = try? JSONDecoder().decode(RaisedAlert.self, from: Data(row.blob(0))) { alerts.append(alert) }
        }
        return alerts
    }

    func newestDate() throws -> Date? {
        var date: Date?
        try connection.run(
            "SELECT slot FROM sample WHERE detail = ? ORDER BY slot DESC LIMIT 1",
            binding: [.integer(HistoryDetail.everyReading.rawValue)]
        ) { date = Date(milliseconds: $0.integer(0)) }
        return date
    }

    func prune(keeping retention: HistoryRetention, now: Date) throws {
        try connection.transaction {
            for detail in HistoryDetail.allCases {
                let oldest = now.addingTimeInterval(-min(detail.reach + detail.slot, retention.span))
                try connection.run(
                    "DELETE FROM sample WHERE detail = ? AND slot < ?",
                    binding: [.integer(detail.rawValue), .integer(oldest.milliseconds)]
                )
            }
            let oldest = now.addingTimeInterval(-retention.span)
            try connection.run("DELETE FROM alert WHERE date < ?", binding: [.integer(oldest.milliseconds)])
        }
    }

    /// Samples dated in the future exist if the clock was once wrong.
    func deleteSamples(after date: Date) throws {
        // One detail at a time, because without it the primary key is no help and the whole table is read.
        for detail in HistoryDetail.allCases {
            try connection.run(
                "DELETE FROM sample WHERE detail = ? AND slot > ?",
                binding: [.integer(detail.rawValue), .integer(date.milliseconds)]
            )
        }
    }

    /// Alerts store their app's path themselves, so only samples refer to names.
    func deleteUnusedNames() throws {
        defer { try? names.load() }
        try connection.transaction {
            var used: Set<Int> = []
            try connection.run("SELECT reading, content FROM sample") { row in
                used.insert(row.integer(0))
                PackedSample.collectNameIDs(in: row.blob(1), into: &used)
            }
            try names.delete(except: used)
        }
    }

    /// SQLite otherwise keeps the space of deleted rows for new ones.
    func compact() throws {
        try connection.execute("VACUUM; PRAGMA wal_checkpoint(TRUNCATE);")
    }
}

extension Date {
    fileprivate init(milliseconds: Int) {
        self.init(timeIntervalSince1970: Double(milliseconds) / 1000)
    }

    fileprivate var milliseconds: Int { Int((timeIntervalSince1970 * 1000).rounded()) }
}
