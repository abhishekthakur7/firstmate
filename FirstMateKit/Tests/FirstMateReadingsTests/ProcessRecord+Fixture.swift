import Foundation
@testable import FirstMateReadings

func process(
    _ pid: Int32,
    at path: String,
    parent: Int32 = 1,
    responsible: Int32? = nil,
    coalition: UInt64? = nil,
    startedAt: TimeInterval = 0
) -> ProcessRecord {
    ProcessRecord(
        id: ProcessIdentity(pid: pid, startedAt: Date(timeIntervalSinceReferenceDate: startedAt)),
        parent: parent,
        responsible: responsible,
        coalition: coalition.map { CoalitionID($0) },
        name: String(path.split(separator: "/").last ?? ""),
        executablePath: path
    )
}
