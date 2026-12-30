import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct PopoverOverview: View {
    @Environment(\.theme) private var theme
    let pages: [Page]
    let readings: OverviewReadings
    let show: (Page.ID) -> Void

    var body: some View {
        VStack(spacing: 8) {
            MacStatus(readings: readings, show: { show($0.rawValue) })
            PopoverCard {
                VStack(spacing: 0) {
                    ForEach(pages) { page in
                        if let glance = page.glance { row(for: page, glance) }
                    }
                }
            }
            if let reading = readings.cpu.snapshot?.current {
                TopApps(title: "Busiest right now, in % of one core", apps: reading.apps, count: 3, value: \.percent) {
                    $0.percent.percent(decimals: theme.metrics.figureDecimals)
                }
            }
        }
    }

    private func row(for page: Page, _ glance: Glance) -> some View {
        let figure = glance.row(theme.voice)
        return GlanceRow(
            name: glance.label.name,
            symbol: page.look.symbol,
            subject: page.look.subject,
            value: figure?.value ?? "–",
            remark: figure?.remark ?? "",
            isProblem: figure?.isProblem ?? false,
            trend: (figure?.trend ?? Trend(points: [], ceiling: 1)).sparkline(color: theme.palette.hue(of: page.look.subject)),
            isFirst: page.id == pages.first?.id,
            open: { show(page.id) }
        )
    }
}
