import SwiftUI

extension View {
    /// Takes the keyboard whenever a row is selected, and performs the command whose shortcut is pressed.
    func keyboardCommands(
        selectedRow: AnyHashable?,
        commands: @escaping () -> [TableCommand]
    ) -> some View {
        modifier(SelectionKeyboardCommands(selectedRow: selectedRow, commands: commands))
    }
}

private struct SelectionKeyboardCommands: ViewModifier {
    @FocusState private var isFocused: Bool
    let selectedRow: AnyHashable?
    let commands: () -> [TableCommand]

    func body(content: Content) -> some View {
        content
            .focusable()
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(phases: .down) { press in
                guard let command = commands().command(for: press) else { return .ignored }
                command.perform()
                return .handled
            }
            .onChange(of: selectedRow) { isFocused = true }
    }
}
