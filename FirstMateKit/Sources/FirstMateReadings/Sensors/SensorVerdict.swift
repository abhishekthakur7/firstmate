/// Judges the processor alone.
public enum SensorVerdict: Equatable, Sendable {
    case cool, warm, hot
    /// Reported by macOS, whatever the sensors show.
    case overheating
    /// First Mate knows of no processor sensor in this Mac.
    case unknown

    /// An estimate may include a safety margin of several degrees, so it never counts as `hot`.
    public init(isOverheating: Bool, isEstimate: Bool, recent samples: [ReadingSample]) {
        if isOverheating {
            self = .overheating
            return
        }
        let samples = samples.latestHalfMinute()
        guard let summary = SeriesSummary(of: .processorTemperature, in: samples) else {
            self = .unknown
            return
        }
        self = switch HeatLevel(celsius: summary.average) {
        case .cool: .cool
        case .warm, .working: .warm
        case .hot: isEstimate ? .warm : .hot
        }
    }

    public var isProblem: Bool { self == .hot || self == .overheating }
}
