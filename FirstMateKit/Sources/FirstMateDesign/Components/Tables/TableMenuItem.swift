/// A context menu item that leaves the app or process as it is, unlike a `TableCommand`.
public struct TableMenuItem: Identifiable {
    enum Content {
        case action(() -> Void)
        case submenu([TableMenuItem])
    }

    let title: String
    let content: Content

    public var id: String { title }

    public init(_ title: String, perform: @escaping () -> Void) {
        self.title = title
        content = .action(perform)
    }

    public init(_ title: String, items: [TableMenuItem]) {
        self.title = title
        content = .submenu(items)
    }
}
