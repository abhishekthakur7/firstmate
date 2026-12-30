import FirstMateReadings
import Observation

@Observable
public final class Navigation {
    var selection: Page.ID
    var showsSidebar = true
    var searchText = ""
    var chart = ChartFocus()
    private(set) var searchFocusRequests = 0
    private(set) var revealRequests = 0

    public init(startingAt page: Page.ID) {
        selection = page
    }

    public func show(_ page: Page.ID) {
        selection = page
    }

    /// A reading's page has the same identifier as the reading.
    func showPage(of reading: ReadingID) {
        selection = reading.rawValue
    }

    public func show(_ destination: ChartDestination) {
        showPage(of: destination.reading)
        chart.turn(to: destination.app, at: destination.moment, since: destination.start, now: .now)
        revealChart()
    }

    /// For an app named beside a chart. The range and the marked moment stay.
    func showOnChart(_ app: AppIdentity) {
        chart.app = app
        revealChart()
    }

    /// The request waits until a page with a search field is shown.
    func focusSearch() {
        searchFocusRequests += 1
    }

    /// A page hides its chart during a search. One that is only now being opened starts at its top.
    private func revealChart() {
        searchText = ""
        revealRequests += 1
    }
}
