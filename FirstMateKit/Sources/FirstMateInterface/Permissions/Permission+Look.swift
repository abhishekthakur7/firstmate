import FirstMateDesign
import FirstMateReadings

extension Permission {
    var symbol: String {
        switch self {
        case .notifications: "bell"
        case .audio: "waveform"
        case .location: "location"
        }
    }

    var subject: Subject {
        switch self {
        case .notifications: .sensors
        case .audio: .sound
        case .location: .network
        }
    }
}
