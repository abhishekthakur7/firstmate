import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct SensorCards: View {
    @Environment(\.theme) private var theme
    let reading: SensorReading
    let verdict: SensorVerdict
    let wording: SensorWording

    var body: some View {
        if !reading.temperatures.isEmpty {
            temperatures
        }
        if !reading.fans.isEmpty {
            fans
        }
        if !reading.power.isEmpty || !reading.accessories.isEmpty {
            CardRow {
                if !reading.power.isEmpty { electricity }
                if !reading.accessories.isEmpty { accessories }
            }
        }
    }

    private var temperatures: some View {
        Card("Temperatures", detail: wording.temperaturesNote(for: verdict, in: reading)) {
            TemperatureList(reading.temperatures.map { sensor in
                let level = HeatLevel(celsius: sensor.celsius, isEstimate: sensor.isEstimate)
                return .init(
                    name: wording.name(of: sensor),
                    value: wording.temperature(sensor),
                    fraction: sensor.celsius / 100,
                    heat: level.heat,
                    remark: wording.remark(on: level)
                )
            })
        }
    }

    private var fans: some View {
        Card("Fans", detail: wording.fanNote) {
            FanList(reading.fans.map { fan in
                let speed = wording.speed(of: fan)
                return .init(
                    name: wording.name(of: fan),
                    speed: speed.value,
                    unit: speed.unit,
                    range: wording.range(of: fan),
                    fraction: fan.range.map { fan.speed / $0.upperBound } ?? 0
                )
            })
        }
    }

    private var electricity: some View {
        Card(wording.powerTitle) {
            FigureTable(headings: ["Power", "Voltage", "Current"], rows: reading.power.map {
                .init(wording.name(of: $0), figures: wording.figures(of: $0))
            })
        }
    }

    private var accessories: some View {
        Card("Accessories") {
            let lowestFirst = reading.accessories.sorted { ($0.charge, $0.name) < ($1.charge, $1.name) }
            AccessoryList(lowestFirst.map { accessory in
                .init(
                    id: accessory.id,
                    name: accessory.name,
                    symbol: accessory.kind.symbol,
                    percent: accessory.charge,
                    isLow: accessory.isLow
                )
            })
        }
    }
}

extension AccessoryBattery.Kind {
    fileprivate var symbol: String {
        switch self {
        case .mouse: "computermouse"
        case .keyboard: "keyboard"
        case .trackpad: "rectangle.and.hand.point.up.left"
        case .headphones: "headphones"
        case .other: "battery.100"
        }
    }
}
