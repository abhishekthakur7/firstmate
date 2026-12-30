/// The raw values are saved with the user's settings and used in launch arguments, so they must not change.
public enum AlertKind: String, CaseIterable, Sendable {
    case busyProcessor = "cpu"
    case growingMemory = "memoryGrowth"
    case memoryPressure
    case heavyWriting = "diskWriting"
    case lowDiskSpace = "diskSpace"
    case heavyTraffic = "networkUse"

    public var reading: ReadingID {
        switch self {
        case .busyProcessor: CPUReading.id
        case .growingMemory, .memoryPressure: MemoryReading.id
        case .heavyWriting, .lowDiskSpace: DiskReading.id
        case .heavyTraffic: NetworkReading.id
        }
    }
}
