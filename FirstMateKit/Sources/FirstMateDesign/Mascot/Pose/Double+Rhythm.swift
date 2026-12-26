import Foundation

/// Times are in seconds.
nonisolated extension Double {
    /// A sine wave between -1 and 1, shifted by `phase` radians.
    func swing(every period: Double, phase: Double = 0) -> Double {
        sin(self * 2 * .pi / period + phase)
    }

    /// Goes smoothly from 0 at `start` to 1 at `end`.
    func rise(from start: Double, to end: Double) -> Double {
        Easing.smooth.value(at: ((self - start) / (end - start)).clamped(to: 0...1))
    }

    /// Goes from 0 at `start` up to 1 and back to 0 at `end`, taking `ramp` seconds each way.
    func swell(from start: Double, to end: Double, ramp: Double) -> Double {
        rise(from: start, to: start + ramp) * (1 - rise(from: end - ramp, to: end))
    }

    /// The remainder in `0..<length`, also for negative numbers.
    func wrapped(to length: Double) -> Double {
        let rest = truncatingRemainder(dividingBy: length)
        return rest < 0 ? rest + length : rest
    }

    func clamped(to range: ClosedRange<Double>) -> Double {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
