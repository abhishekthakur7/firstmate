import SwiftUI

extension NativeTheme {
    @ViewBuilder func separator<Row: Identifiable>(above row: Row, in rows: [Row]) -> some View {
        if row.id != rows.first?.id { palette.line.frame(height: 1) }
    }
}
