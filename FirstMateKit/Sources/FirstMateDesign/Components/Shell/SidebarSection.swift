public struct SidebarSection: Identifiable {
    /// Empty for pages without a heading.
    let title: String
    /// Footer sections stay at the bottom of the sidebar and show no title.
    let isFooter: Bool
    let items: [SidebarItem]

    public var id: String { title }

    public init(title: String, isFooter: Bool, items: [SidebarItem]) {
        self.title = title
        self.isFooter = isFooter
        self.items = items
    }
}
