/// Judged by pressure and not by use, because macOS keeps memory nearly full even when there is plenty.
public enum MemoryVerdict: Sendable {
    case comfortable
    /// Like `short`, names an app only when it holds enough memory for closing it to help.
    case tight(AppUsage<MemoryFigures>?)
    case short(AppUsage<MemoryFigures>?)
    /// macOS did not report the memory pressure.
    case unknown

    private static let notableShare = 0.2

    public init(_ reading: MemoryReading) {
        let largest = reading.apps.leader().flatMap { app in
            (app.total.value?.footprint ?? 0) >= reading.composition.total * Self.notableShare ? app : nil
        }
        self = switch reading.pressure {
        case .normal: .comfortable
        case .high: .tight(largest)
        case .critical: .short(largest)
        case nil: .unknown
        }
    }

    public var isProblem: Bool { if case .short = self { true } else { false } }
}
