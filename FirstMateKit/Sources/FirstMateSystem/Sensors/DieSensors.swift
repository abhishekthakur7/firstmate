import FirstMateReadings

/// The SMC keys that hold the temperature of each part of the chip.
///
/// These keys are undocumented and differ from chip to chip. Each spot on the chip usually has two or three
/// consecutive keys: its temperature, that temperature plus a safety margin of about 6 °C, and the peak
/// of the second. `verifiedGroups` lists only plain temperatures, for chips on which they have been
/// identified. On any other chip the keys are chosen by prefix, which includes the ones with the margin.
struct DieSensors {
    struct Group {
        let part: TemperatureSensor.Part
        let keys: [SMCKey]
    }

    let groups: [Group]
    let isEstimate: Bool

    init(chipName: String, keys: [SMCKey]) {
        if let groups = Self.verifiedGroups[chipName] {
            self.groups = groups
            isEstimate = false
        } else {
            groups = [
                Group(part: .processor, keys: keys.filter { $0.name.hasPrefix("Tp") || $0.name.hasPrefix("Te") }),
                Group(part: .graphics, keys: keys.filter { $0.name.hasPrefix("Tg") }),
            ]
            isEstimate = true
        }
    }

    /// Identified by loading one part at a time and watching which keys rose, and by comparing with the
    /// sensors named in the device tree. `Te0R` is missing because it follows the graphics cores.
    private static let verifiedGroups: [String: [Group]] = [
        "Apple M3 Pro": [
            Group(part: .performanceCores, keys: [
                "Tp04", "Tp0C", "Tp0K", "Tp0R", "Tp0U", "Tp0a", "Tp0g",
                "Tp0m", "Tp0u", "Tp0y", "Tp16", "Tp1E", "Tp1I", "Tp1Q",
            ]),
            Group(part: .efficiencyCores, keys: ["Te04", "Te0G"]),
            Group(part: .graphics, keys: [
                "Tg00", "Tg04", "Tg0C", "Tg0K", "Tg0U", "Tg0u", "Tg12", "Tg1A", "Tg1k",
            ]),
            Group(part: .elsewhereOnChip, keys: ["Th00", "Th04", "Th08", "Th0C"]),
        ],
    ]
}
