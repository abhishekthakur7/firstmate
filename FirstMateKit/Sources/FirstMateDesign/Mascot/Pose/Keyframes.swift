/// One number over time, written as `time:value` pairs such as `0:0 .4:0 .65:1b`. The letter after a
/// value is the ``Easing`` towards it; without a letter it is smooth.
nonisolated struct Keyframes: Sendable {
    private struct Key {
        let time: Double
        let value: Double
        let easing: Easing
    }

    private let keys: [Key]

    private init(keys: [Key]) {
        self.keys = keys
    }

    init(_ text: String) {
        keys = text.split(separator: " ").map { word in
            let easing = word.last.flatMap(Easing.init)
            let numbers = (easing == nil ? word : word.dropLast()).split(separator: ":").compactMap { Double($0) }
            precondition(numbers.count == 2, "Not a keyframe: \(word)")
            return Key(time: numbers[0], value: numbers[1], easing: easing ?? .smooth)
        }
    }

    /// The last value, held from time 0.
    var heldAtEnd: Keyframes { Keyframes(keys: [Key(time: 0, value: keys[keys.count - 1].value, easing: .smooth)]) }

    func value(at time: Double) -> Double {
        guard let next = keys.firstIndex(where: { time < $0.time }) else { return keys[keys.count - 1].value }
        guard next > 0 else { return keys[0].value }
        let from = keys[next - 1], to = keys[next]
        return from.value + (to.value - from.value) * to.easing.value(at: (time - from.time) / (to.time - from.time))
    }

    /// The distance travelled since the first key, with the keyframes read as a speed.
    func distance(at time: Double) -> Double {
        var distance = 0.0
        for (from, to) in zip(keys, keys.dropFirst()) where time > from.time {
            let length = to.time - from.time, share = min((time - from.time) / length, 1)
            distance += length * (from.value * share + (to.value - from.value) * to.easing.area(to: share))
        }
        let last = keys[keys.count - 1]
        return distance + max(time - last.time, 0) * last.value
    }
}
