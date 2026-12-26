import FirstMateReadings

struct Thermometers {
    private static let storageTemperature: SMCKey = "TH0x"
    /// Celsius. Sensors in a part of the chip that is switched off report zero or less.
    private static let plausibleRange = 5.0...125.0

    let controller: SystemManagementController
    let die: DieSensors

    func read() -> [TemperatureSensor] {
        die.groups.flatMap(readings) + [
            single(.storage, Self.storageTemperature),
            single(.battery, .batteryTemperature),
        ].compactMap(\.self)
    }

    private func readings(of group: DieSensors.Group) -> [TemperatureSensor] {
        let values = group.keys.compactMap(temperature)
        guard let hottest = values.max() else { return [] }
        func sensor(_ scope: TemperatureSensor.Scope, _ celsius: Double) -> TemperatureSensor {
            TemperatureSensor(part: group.part, scope: scope, celsius: celsius, isEstimate: die.isEstimate)
        }
        if group.part == .elsewhereOnChip { return [sensor(.hottestSpot, hottest)] }
        return [
            sensor(.hottestSpot, hottest),
            sensor(.average, values.reduce(0, +) / Double(values.count)),
        ]
    }

    private func single(_ part: TemperatureSensor.Part, _ key: SMCKey) -> TemperatureSensor? {
        temperature(at: key).map { TemperatureSensor(part: part, scope: .whole, celsius: $0) }
    }

    private func temperature(at key: SMCKey) -> Double? {
        controller.number(for: key).flatMap { Self.plausibleRange.contains($0) ? $0 : nil }
    }
}
