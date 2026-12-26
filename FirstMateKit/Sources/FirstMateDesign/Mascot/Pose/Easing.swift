/// How a value moves from one keyframe to the next. The raw value is the letter that ``Keyframes`` are written with.
nonisolated enum Easing: Character {
    case smooth = "s"
    case out = "o"
    case `in` = "i"
    case overshoot = "b"
    /// Keeps the old value until the next keyframe.
    case hold = "x"
    case linear = "l"

    func value(at share: Double) -> Double {
        let left = share - 1
        return switch self {
        case .smooth: share * share * (3 - 2 * share)
        case .out: 1 + left * left * left
        case .in: share * share * share
        case .overshoot: 1 + 2.9 * left * left * left + 1.9 * left * left
        case .hold: share < 1 ? 0 : 1
        case .linear: share
        }
    }

    /// The integral of the curve from 0 to `share`. Simpson's rule is exact because no curve is above cubic.
    func area(to share: Double) -> Double {
        self == .hold ? 0 : share / 6 * (value(at: 0) + 4 * value(at: share / 2) + value(at: share))
    }
}
