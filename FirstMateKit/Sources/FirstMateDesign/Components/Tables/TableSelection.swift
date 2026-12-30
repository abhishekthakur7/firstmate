import SwiftUI

struct TableSelection {
    let row: Binding<AnyHashable?>
    let isFocused: Bool
    let focus: FocusState<Bool>.Binding
    let commands: (AnyHashable) -> [TableCommand]
    let menuItems: (AnyHashable) -> [TableMenuItem]

    /// Takes the keyboard too, so that the shortcuts reach the row.
    func select(_ id: AnyHashable) {
        row.wrappedValue = id
        focus.wrappedValue = true
    }
}
