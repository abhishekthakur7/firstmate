import FirstMateReadings
import Observation

@Observable
public final class Navigation {
    var selection: Page.ID
    var showsSidebar = true
    var searchText = ""
    private(set) var searchFocusRequests = 0

    public init(startingAt page: Page.ID) {
        selection = page
    }

    public func show(_ page: Page.ID) {
        selection = page
    }

    /// A reading's page has the same identifier as the reading.
    public func showPage(of reading: ReadingID) {
        selection = reading.rawValue
    }

    /// Has no effect on pages without a search field.
    func focusSearch() {
        searchFocusRequests += 1
    }
}
