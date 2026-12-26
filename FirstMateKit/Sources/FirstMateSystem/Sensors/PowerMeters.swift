import FirstMateReadings

struct PowerMeters {
    private static let systemVoltage: SMCKey = "VP0R"
    private static let batteryMillivolts: SMCKey = "B0AV"
    private static let batteryMilliamperes: SMCKey = "B0AC"
    private static let adapterPower: SMCKey = "PDTR"
    private static let adapterVoltage: SMCKey = "VD0R"
    private static let adapterCurrent: SMCKey = "ID0R"
    /// Without an adapter the reading is a few millivolts. No charger supplies less than 5 V.
    private static let minimumAdapterVoltage = 4.0

    let controller: SystemManagementController

    func read() -> [PowerFlow] {
        [wholeMac, battery, adapter].compactMap(\.self)
    }

    private var wholeMac: PowerFlow {
        let watts = controller.positiveNumber(for: .systemPower)
        let volts = controller.positiveNumber(for: Self.systemVoltage)
        return PowerFlow(
            place: .wholeMac,
            watts: watts,
            volts: volts,
            amperes: watts.flatMap { watts in volts.map { watts / $0 } },
            isCurrentEstimated: true
        )
    }

    private var battery: PowerFlow? {
        guard
            let volts = controller.positiveNumber(for: Self.batteryMillivolts).map({ $0 / 1000 }),
            let amperes = controller.number(for: Self.batteryMilliamperes).map({ $0 / 1000 })
        else { return nil }
        return PowerFlow(place: .battery, watts: abs(volts * amperes), volts: volts, amperes: amperes)
    }

    private var adapter: PowerFlow {
        guard let volts = controller.number(for: Self.adapterVoltage), volts >= Self.minimumAdapterVoltage else {
            return PowerFlow(place: .adapter, watts: nil, volts: nil, amperes: nil)
        }
        return PowerFlow(
            place: .adapter,
            watts: controller.number(for: Self.adapterPower),
            volts: volts,
            amperes: controller.number(for: Self.adapterCurrent)
        )
    }
}
