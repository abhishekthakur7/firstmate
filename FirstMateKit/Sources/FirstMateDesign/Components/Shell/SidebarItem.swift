public struct SidebarItem: Identifiable {
    public let id: String
    let title: String
    let symbol: String
    let subject: Subject
    /// Read inside the row that shows it, so that a new value redraws that row and not the window.
    let value: @MainActor () -> String?

    public init(
        id: String,
        title: String,
        symbol: String,
        subject: Subject,
        value: @escaping @MainActor () -> String?
    ) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.subject = subject
        self.value = value
    }
}
