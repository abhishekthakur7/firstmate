import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct EnergyChart: View {
    /// In watts. Keeps an idle Mac from filling the graph.
    static let lowestCeiling = 12.0

    private enum Quantity {
        case power, battery
    }

    @Environment(\.theme) private var theme
    @State private var quantity = Quantity.power
    let snapshot: ReadingSnapshot<EnergyReading>
    let wording: EnergyWording

    var body: some View {
        HistoryChartCard(wording.powerTitle, switcher: switcher, snapshot: snapshot) { period in
            switch quantity {
            case .power: power(over: period)
            case .battery: battery(over: period)
            }
        } side: { period in
            Ranking(
                title: wording.rankingTitle,
                period: period,
                voice: wording.voice,
                color: color,
                format: wording.estimatedWatts
            )
        }
    }

    private var color: Color { theme.palette.hue(of: .energy) }

    private var batteryTitle: String { "Battery level" }

    private var switcher: AnyView? {
        guard snapshot.current.battery != nil else { return nil }
        return AnyView(SegmentedChoice(
            selection: $quantity,
            options: [.init(.power, title: wording.powerTitle), .init(.battery, title: batteryTitle)]
        ))
    }

    private func power(over period: ChartPeriod) -> some View {
        TimelineChart(
            series: [period.series("Power", .powerDraw, color: color, voice: wording.voice, format: wording.watts)],
            period: period,
            ceiling: Self.powerCeiling(above: period.highestValue(of: [.powerDraw])),
            voice: wording.voice,
            valueLabel: EnergyWording.wholeWatts
        )
    }

    private func battery(over period: ChartPeriod) -> some View {
        TimelineChart(
            series: [
                period.series("Charge", .batteryLevel, color: color, voice: wording.voice, format: \.wholePercent),
            ],
            period: period,
            ceiling: 100,
            voice: wording.voice,
            valueLabel: \.wholePercent
        )
        .environment(\.chartTitle, batteryTitle)
    }

    /// Every ceiling is divisible by four, so the grid lines fall on whole watts.
    static func powerCeiling(above peak: Double) -> Double {
        [lowestCeiling, 20, 40, 60, 80, 100, 160, 240].first { $0 >= peak * 1.1 } ?? (peak / 100).rounded(.up) * 100
    }
}
