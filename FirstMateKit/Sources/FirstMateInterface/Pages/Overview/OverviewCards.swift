import FirstMateDesign
import FirstMateReadings
import SwiftUI

/// Each part observes only the readings it shows, so that a new one redraws as little as possible.
struct OverviewCards: View {
    @Environment(\.theme) private var theme
    let readings: OverviewReadings
    /// Read in advance for a picture, which is drawn before a view could load it.
    var gpuHistory: [HistoryPeriod: PeriodSummary] = [:]
    /// Nil in a picture, where nothing can be clicked.
    var show: ((ReadingID) -> Void)?

    var body: some View {
        MacStatus(readings: readings, show: show)
        HeldWhileHidden { readings.memory.snapshot?.current.apps } content: { apps in
            if let apps { MemoryByAppCard(apps: apps, wording: MemoryWording(voice: theme.voice)) }
        }
        ReadingCards(readings: readings, gpuHistory: gpuHistory, show: show)
        CardRow {
            BusiestAppsCard(cpu: readings.cpu)
            RecentAlertsCard()
        }
    }
}
