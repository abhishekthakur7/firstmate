import SwiftUI
import Testing
@testable import FirstMateInterface

struct PageMenuTests {
    @Test func numberKeysFollowSidebarSkippingPagesThatTakeNone() {
        // Ten monitor pages, so that the number keys run out.
        let pages = [page("settings", in: .footer), page("projects", in: .thisMac, takesNumberKey: false)]
            + (1...10).map { page("\($0)", in: .monitor) }
        let menu = pages.menu
        let monitorPages = (1...10).map { "\($0)" }
        #expect(menu.map(\.page.id) == ["projects"] + monitorPages)
        #expect(menu.map(\.numberKey) == [nil, 1, 2, 3, 4, 5, 6, 7, 8, 9, nil])
    }

    private func page(_ id: String, in placement: Page.Placement, takesNumberKey: Bool = true) -> Page {
        Page(
            id: id, look: PageLook(title: id, symbol: "", subject: .app), subtitle: { _ in "" }, placement: placement,
            takesNumberKey: takesNumberKey
        ) { EmptyView() }
    }
}
