import FirstMateDesign
import FirstMateReadings

extension MascotState {
    /// The mood for a verdict, the same wherever the verdict is shown.
    init(for concern: MacConcern?) {
        self = switch (concern?.cause, concern?.isProblem) {
        case (nil, _): .steady
        case (.heat, _): .hot
        case (_, true): .struggling
        default: .busy
        }
    }
}
