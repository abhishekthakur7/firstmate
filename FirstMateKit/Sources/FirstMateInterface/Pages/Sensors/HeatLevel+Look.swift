import FirstMateDesign
import FirstMateReadings

extension HeatLevel {
    var heat: Heat {
        switch self {
        case .cool: .cool
        case .warm: .warm
        case .working: .working
        case .hot: .hot
        }
    }
}
