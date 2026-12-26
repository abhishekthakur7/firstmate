import SwiftUI

public struct TableSectionContent {
    let title: String
    let detail: String
    let filter: TableFilter
    /// All disabled while no row is selected.
    let commands: [TableCommand]
    /// Explains the commands. Nil while no row is selected.
    let hint: String?
    let rows: AnyView
}
