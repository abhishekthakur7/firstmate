import FirstMateDesign
import SwiftUI

/// One entry in the sidebar and everything the window needs to show it.
public struct Page: Identifiable {
    public enum Placement: Hashable {
        /// Above the first heading.
        case top
        /// Under the given heading. Headings appear in the order they are first used.
        case section(String)
        case footer
    }

    struct PopoverPart {
        let title: String
        let content: () -> AnyView

        init(title: String, @ViewBuilder content: @escaping () -> some View) {
            self.title = title
            self.content = { AnyView(content()) }
        }
    }

    public let id: String
    let look: PageLook
    let subtitle: (Voice) -> String
    let placement: Placement
    /// The live value beside the page's name.
    let value: @MainActor () -> String?
    let glance: Glance?
    /// Set for pages that have a tab in the popover but no figure for the menu bar.
    let popoverTab: PopoverPart?
    /// Whether the page has an apps table, which is what the search field searches.
    let listsApps: Bool
    /// Whether the page gets one of ⌘1 to ⌘9, while there are any left.
    let takesNumberKey: Bool
    let content: () -> AnyView

    init(
        id: String,
        look: PageLook,
        subtitle: @escaping (Voice) -> String,
        placement: Placement,
        value: @escaping @MainActor () -> String? = { nil },
        glance: Glance? = nil,
        popoverTab: PopoverPart? = nil,
        listsApps: Bool = true,
        takesNumberKey: Bool = true,
        @ViewBuilder content: @escaping () -> some View
    ) {
        self.id = id
        self.look = look
        self.subtitle = subtitle
        self.placement = placement
        self.value = value
        self.glance = glance
        self.popoverTab = popoverTab
        self.listsApps = listsApps
        self.takesNumberKey = takesNumberKey
        self.content = { AnyView(content()) }
    }
}

extension [Page] {
    /// In the order of the sidebar.
    var bySection: [(placement: Page.Placement, pages: [Page])] {
        var placements: [Page.Placement] = []
        for page in self where !placements.contains(page.placement) { placements.append(page.placement) }
        return placements.map { placement in (placement, filter { $0.placement == placement }) }
    }

    /// The pages in the View menu. Those in the footer are in the app menu instead.
    var menu: [(page: Page, numberKey: Int?)] {
        var numberKeys = (1...9).makeIterator()
        return bySection.filter { $0.placement != .footer }.flatMap(\.pages).map { page in
            (page, page.takesNumberKey ? numberKeys.next() : nil)
        }
    }
}

extension Page.Placement {
    static let monitor = Self.section("Monitor")
    static let thisMac = Self.section("This Mac")
}
