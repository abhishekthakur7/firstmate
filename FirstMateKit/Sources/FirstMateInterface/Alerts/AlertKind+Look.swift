import FirstMateReadings

extension AlertKind {
    var look: PageLook {
        switch self {
        case .busyProcessor: .cpu
        case .growingMemory, .memoryPressure: .memory
        case .heavyWriting: .disk
        case .heavyTraffic: .network
        }
    }
}
