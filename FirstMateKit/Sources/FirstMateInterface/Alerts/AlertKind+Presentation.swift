import FirstMateDesign
import FirstMateReadings
import Foundation

/// Everything the interface knows about a kind of alert, except its words, which are in `AlertWording`.
extension AlertKind {
    var look: PageLook {
        switch self {
        case .busyProcessor: .cpu
        case .growingMemory, .memoryPressure: .memory
        case .heavyWriting, .lowDiskSpace: .disk
        case .heavyTraffic: .network
        }
    }

    /// Pictured on the notification.
    var mascot: MascotState {
        switch self {
        case .busyProcessor: .busy
        case .growingMemory, .memoryPressure, .heavyWriting, .lowDiskSpace, .heavyTraffic: .struggling
        }
    }

    var limitChoices: [Double] {
        switch self {
        case .busyProcessor: [50, 90, 200, 400]
        case .growingMemory: [0.5, 1, 2, 4].map { $0 * 1_073_741_824 }
        case .memoryPressure: [MemoryPressure.high, .critical].map { Double($0.rawValue) }
        case .heavyWriting: [5e9, 10e9, 20e9, 50e9, 100e9]
        case .lowDiskSpace: [5e9, 10e9, 25e9, 50e9]
        case .heavyTraffic: [1e9, 5e9, 10e9, 50e9]
        }
    }

    /// Empty for a kind whose window the user is not offered.
    var windowChoices: [TimeInterval] {
        switch self {
        case .busyProcessor: [300, 600, 1800]
        case .growingMemory, .heavyWriting, .heavyTraffic: [1800, 3600, 7200]
        case .memoryPressure, .lowDiskSpace: []
        }
    }
}
