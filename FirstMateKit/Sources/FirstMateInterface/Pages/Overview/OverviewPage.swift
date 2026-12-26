import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let overview = PageLook(title: "Overview", symbol: "gauge.with.needle", subject: .overview)
}

extension Page {
    static let overviewID = "overview"

    public static func overview(_ readings: OverviewReadings) -> Page {
        Page(
            id: overviewID,
            look: .overview,
            subtitle: { OverviewWording(voice: $0).subtitle },
            placement: .top,
            listsApps: false
        ) {
            OverviewPage(readings: readings)
        }
    }
}

struct OverviewPage: View {
    @Environment(Navigation.self) private var navigation
    let readings: OverviewReadings

    var body: some View {
        PageLayout {
            OverviewCards(readings: readings, show: navigation.showPage)
        }
    }
}
