import SwiftUI

public struct ShellContent {
    let sections: [SidebarSection]
    let selection: Binding<String>
    let showsSidebar: Binding<Bool>
    let title: String
    let subtitle: String
    /// Nil on pages without apps to search.
    let search: SearchContent?
    /// Nil on pages that cannot be shared as an image.
    let share: (() -> Void)?
    let page: AnyView

    var scrollingSections: [SidebarSection] { sections.filter { !$0.isFooter } }
    var footerItems: [SidebarItem] { sections.filter(\.isFooter).flatMap(\.items) }
}
