import SwiftUI

struct TableSelection {
    let row: Binding<AnyHashable?>
    let commands: (AnyHashable) -> [TableCommand]
    let menuItems: (AnyHashable) -> [TableMenuItem]
}
