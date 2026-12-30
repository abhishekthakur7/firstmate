import FirstMateDesign
import FirstMateReadings
import Foundation

struct DiskWording {
    let voice: Voice

    var subtitle: String {
        voice.pick(
            plain: "What is left, and which apps read and write",
            terse: "Free space, and which apps read and write"
        )
    }

    var freeTitle: String { voice.pick(plain: "Free space", terse: "Free") }
    /// Already counted as free space, so the plain label says that it needs no action.
    var purgeableLabel: String { voice.pick(plain: "Clears itself", terse: "Purgeable") }
    var topAppRemark: String { voice.pick(plain: "on average, over 4 minutes", terse: "Average, last 4 minutes") }
    var chartTitle: String { voice.pick(plain: "Reading and writing", terse: "Disk activity") }
    var chartUnavailable: String { "macOS does not report disk activity on this Mac." }
    var rankingTitle: String { "Most disk activity" }
    var readingLabel: String { voice.pick(plain: "Reading", terse: "Read") }
    var writingLabel: String { voice.pick(plain: "Writing", terse: "Write") }

    func size(_ bytes: Double) -> ByteText {
        .storage(bytes, decimals: voice == .plain ? 0 : 1)
    }

    func freeUnit(_ unit: String) -> String { voice.pick(plain: " \(unit) free", terse: " \(unit)") }

    func freeSpace(on volume: Volume) -> String {
        voice.pick(
            plain: "\(size(volume.free).text) free of \(size(volume.total).text)",
            terse: "\(size(volume.free).text) free"
        )
    }

    func opening(for verdict: DiskVerdict, free: Double?) -> Opening {
        let left = free.map { "\(size($0).text) is free. " } ?? ""
        let activity = verdict.busiest.map { "\($0.name) is reading and writing the most right now." }
            ?? "No app is reading or writing much right now."
        let mood = MascotState(for: MacConcern(verdict))
        return switch verdict.space {
        case .plenty: ("Plenty of storage left.", left + activity, mood)
        case .gettingLow: ("Storage is getting low.", left + activity, mood)
        case .nearlyFull:
            ("Your storage is nearly full.", left + "Clear out something large to keep your Mac running well.", mood)
        case .unknown: ("Here is what your disk is doing.", activity, mood)
        }
    }

    func remark(on space: DiskVerdict.Space, total: Double) -> String {
        let remark = switch space {
        case .plenty: voice.pick(plain: "Plenty of room left.", terse: "Plenty of room.")
        case .gettingLow: voice.pick(plain: "Worth clearing out soon.", terse: "Getting low.")
        case .nearlyFull: voice.pick(plain: "Hardly any room left.", terse: "Nearly full.")
        case .unknown: ""
        }
        return "of \(size(total).text). \(remark)"
    }
}
