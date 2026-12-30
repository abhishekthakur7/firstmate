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
    @Environment(Navigation.self) private var navigation
    @State private var choice = Quantity.power
    let snapshot: ReadingSnapshot<EnergyReading>
    let wording: EnergyWording

    var body: some View {
        let quantity = quantity
        HistoryChartCard(
            title(of: quantity),
            switcher: switcher,
            snapshot: snapshot,
            apps: AppFigure(
                rankingTitle: wording.rankingTitle,
                color: color,
                format: wording.estimatedWatts,
                axisLabel: EnergyWording.wholeWatts,
                ceiling: Self.powerCeiling
            ),
            unavailable: wording.chartUnavailable
        ) { period in
            switch quantity {
            case .power: power(over: period)
            case .battery: battery(over: period)
            }
        }
    }

    private var color: Color { theme.palette.hue(of: .energy) }

    /// Those the Mac has reported since First Mate opened, so that one missing figure does not take a choice away.
    private var reported: [Quantity] {
        [(Quantity.power, SeriesID.powerDraw), (.battery, .batteryLevel)]
            .filter { snapshot.summaries[$0.1] != nil }
            .map(\.0)
    }

    /// An app's own line is always of its power.
    private var quantity: Quantity {
        if navigation.chart.app != nil { return .power }
        return reported.contains(choice) ? choice : reported.first ?? .power
    }

    private var switcher: AnyView? {
        guard navigation.chart.app == nil, reported.count > 1 else { return nil }
        return AnyView(SegmentedChoice(
            selection: $choice,
            options: reported.map { .init($0, title: title(of: $0)) }
        ))
    }

    private func title(of quantity: Quantity) -> String {
        switch quantity {
        case .power: wording.powerTitle
        case .battery: wording.batteryTitle
        }
    }

    private func power(over period: ChartPeriod) -> ChartFigures {
        ChartFigures(
            series: [period.series("Power", .powerDraw, color: color, voice: wording.voice, format: wording.watts)],
            ceiling: Self.powerCeiling(above: period.highestValue(of: [.powerDraw])),
            valueLabel: EnergyWording.wholeWatts
        )
    }

    private func battery(over period: ChartPeriod) -> ChartFigures {
        ChartFigures(
            series: [
                period.series("Charge", .batteryLevel, color: color, voice: wording.voice, format: \.wholePercent),
            ],
            ceiling: 100,
            valueLabel: \.wholePercent
        )
    }

    /// Every ceiling is divisible by four, so the grid lines fall on whole watts.
    static func powerCeiling(above peak: Double) -> Double {
        [lowestCeiling, 20, 40, 60, 80, 100, 160, 240].first { $0 >= peak * 1.1 } ?? (peak / 100).rounded(.up) * 100
    }
}
