import Foundation

public struct ColumnHeader {
    let title: String
    /// Nil unless the table is sorted by this column.
    let order: SortOrder?
    let sort: () -> Void

    /// - Parameter sort: Called when the header is clicked.
    public init(title: String, order: SortOrder?, sort: @escaping () -> Void) {
        self.title = title
        self.order = order
        self.sort = sort
    }
}
