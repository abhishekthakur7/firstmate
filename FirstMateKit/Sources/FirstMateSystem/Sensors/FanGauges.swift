import FirstMateReadings

struct FanGauges {
    private struct FanKeys {
        let speed: SMCKey
        let slowest: SMCKey
        let fastest: SMCKey
    }

    private let controller: SystemManagementController
    private let fans: [FanKeys]

    init(controller: SystemManagementController, keys: [SMCKey]) {
        self.controller = controller
        let byName = Dictionary(keys.map { ($0.name, $0) }) { first, _ in first }
        // `F0Ac` is the actual speed of the first fan, `F0Mn` and `F0Mx` its minimum and maximum.
        fans = (0..<10).compactMap { index in
            guard
                let speed = byName["F\(index)Ac"],
                let slowest = byName["F\(index)Mn"],
                let fastest = byName["F\(index)Mx"]
            else { return nil }
            return FanKeys(speed: speed, slowest: slowest, fastest: fastest)
        }
    }

    func read() -> [Fan] {
        fans.enumerated().compactMap { index, keys in
            guard let speed = controller.number(for: keys.speed) else { return nil }
            let slowest = controller.number(for: keys.slowest), fastest = controller.number(for: keys.fastest)
            let range = slowest.flatMap { slowest in
                fastest.flatMap { slowest <= $0 ? slowest...$0 : nil }
            }
            return Fan(number: index + 1, speed: speed, range: range)
        }
    }
}
