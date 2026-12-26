import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct BusiestAppsCard: View {
    private static let mostShown = 5

    @Environment(\.theme) private var theme
    @AppStorage(MacOSListing.key) private var listsMacOS = MacOSListing.isOnAtFirst
    let cpu: LiveReading<CPUReading>

    var body: some View {
        Card("Busiest right now", detail: OverviewWording(voice: theme.voice).busiestDetail) {
            HeldWhileHidden { cpu.snapshot?.current.apps } content: { apps in
                AppLines(lines(for: apps ?? []), color: theme.palette.hue(of: .cpu))
            }
        }
    }

    private func lines(for apps: [AppUsage<CPUFigures>]) -> [AppLines.Line] {
        let leaders = apps.filter { (listsMacOS || $0.app != .macOS) && $0.total.value != nil }.prefix(Self.mostShown)
        let largest = leaders.first?.total.value?.percent ?? 0
        return leaders.map { usage in
            AppLines.Line(
                id: usage.app,
                icon: usage.app.icon,
                name: usage.app.name,
                detail: theme.voice.processCount(usage.processes.count),
                value: usage.total.text { $0.percent.percent(decimals: theme.metrics.figureDecimals) },
                fraction: largest > 0 ? (usage.total.value?.percent ?? 0) / largest : 0
            )
        }
    }
}
