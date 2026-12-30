import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct BusiestAppsCard: View {
    private static let mostShown = 5

    @Environment(\.theme) private var theme
    /// Nil in a picture, where nothing can be clicked.
    @Environment(Navigation.self) private var navigation: Navigation?
    @AppStorage(MacOSListing.key) private var listsMacOS = MacOSListing.isOnAtFirst
    @State private var heldOrder: RowOrder?
    let cpu: LiveReading<CPUReading>

    var body: some View {
        Card("Busiest right now", detail: OverviewWording(voice: theme.voice).busiestDetail) {
            HeldWhileHidden { cpu.snapshot?.current.apps } content: { apps in
                AppLines(lines(for: apps ?? []), color: theme.palette.hue(of: .cpu))
            }
        }
        .onHover { isInside in
            let apps = isInside ? cpu.snapshot?.current.apps : nil
            heldOrder = apps.map { RowOrder(of: $0, sortedProcesses: \.processes) }
        }
    }

    private func lines(for apps: [AppUsage<CPUFigures>]) -> [AppLines.Line] {
        let leaders = (heldOrder?.sorted(apps) ?? apps)
            .filter { (listsMacOS || $0.app != .macOS) && $0.total.value != nil }
            .prefix(Self.mostShown)
        let largest = leaders.compactMap(\.total.value?.percent).max() ?? 0
        return leaders.map { usage in
            AppLines.Line(
                id: usage.app,
                icon: usage.app.icon,
                name: usage.app.name,
                detail: theme.voice.processCount(usage.processes.count),
                value: usage.total.text { $0.percent.percent(decimals: theme.metrics.figureDecimals) },
                fraction: largest > 0 ? (usage.total.value?.percent ?? 0) / largest : 0,
                choose: navigation.map { navigation in
                    { navigation.show(ChartDestination(reading: CPUReading.id, app: usage.app, since: .now)) }
                }
            )
        }
    }
}
