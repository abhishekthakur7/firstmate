public struct PopoverTab: Identifiable {
    public let id: String
    public let title: String
    public let symbol: String
    public let subject: Subject

    public init(id: String, title: String, symbol: String, subject: Subject) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.subject = subject
    }
}
