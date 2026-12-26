struct TableRowStatus {
    let isSelected: Bool
    /// Nil unless the pointer is over the row.
    let quickCommand: TableCommand?

    static let idle = TableRowStatus(isSelected: false, quickCommand: nil)
}
