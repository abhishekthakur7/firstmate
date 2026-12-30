import FirstMateReadings
import Foundation

/// The stored form of a sample, about a hundred bytes. Names become IDs from the `NameTable`, figures lose
/// precision to 32 bits, and only the apps with the highest figures are kept.
enum PackedSample {
    private static let maximumApps = 16

    static func pack(_ sample: ReadingSample, slotStart: Date, names: NameTable) throws -> [UInt8] {
        var bytes = PackedBytes()
        bytes.append(sample.count)
        bytes.append(Float(sample.date.timeIntervalSince(slotStart)))
        bytes.append(sample.series.count)
        for (series, value) in sample.series {
            bytes.append(try names.id(of: series.rawValue))
            bytes.append(Float(value))
            guard sample.count > 1 else { continue }
            let peak = sample.peaks[series] ?? .init(value: value, date: sample.date)
            bytes.append(Float(peak.value))
            bytes.append(Float(peak.date.timeIntervalSince(slotStart)))
        }
        let leaders = sample.figuresByApp.filter { $0.value != 0 }.sorted { $0.value > $1.value }.prefix(maximumApps)
        for (app, figure) in leaders {
            bytes.append(try names.id(of: app))
            bytes.append(Float(figure))
        }
        return bytes.bytes
    }

    static func unpack(
        _ buffer: UnsafeRawBufferPointer,
        reading: ReadingID,
        slotStart: Date,
        names: NameTable
    ) -> ReadingSample? {
        var bytes = PackedBytes.Reader(buffer)
        guard let count = bytes.integer(), let offset = bytes.float(), let seriesCount = bytes.integer() else {
            return nil
        }
        var series: [SeriesID: Double] = [:]
        var peaks: [SeriesID: ReadingSample.Peak] = [:]
        for _ in 0..<seriesCount {
            guard let id = bytes.integer().flatMap(names.name).map(SeriesID.init), let value = bytes.float() else {
                return nil
            }
            series[id] = Double(value)
            guard count > 1 else { continue }
            guard let peak = bytes.float(), let peakOffset = bytes.float() else { return nil }
            peaks[id] = .init(value: Double(peak), date: slotStart.addingTimeInterval(Double(peakOffset)))
        }
        var figuresByApp: [AppIdentity: Double] = [:]
        while !bytes.isAtEnd {
            guard let app = bytes.integer().flatMap(names.app), let figure = bytes.float() else { return nil }
            figuresByApp[app] = Double(figure)
        }
        return ReadingSample(
            reading: reading,
            date: slotStart.addingTimeInterval(Double(offset)),
            series: series,
            figuresByApp: figuresByApp,
            count: count,
            peaks: peaks
        )
    }

    static func collectNameIDs(in buffer: UnsafeRawBufferPointer, into ids: inout Set<Int>) {
        var bytes = PackedBytes.Reader(buffer)
        guard let count = bytes.integer(), bytes.float() != nil, let seriesCount = bytes.integer() else { return }
        for _ in 0..<seriesCount {
            guard let id = bytes.integer() else { return }
            ids.insert(id)
            // The value, then its peak and the peak's offset.
            for _ in 0..<(count > 1 ? 3 : 1) { _ = bytes.float() }
        }
        while !bytes.isAtEnd {
            guard let id = bytes.integer(), bytes.float() != nil else { return }
            ids.insert(id)
        }
    }
}
