import AppKit
import SwiftUI

extension View {
    /// Makes a list of rows usable from the keyboard: the arrow keys move the selection and open rows, Escape
    /// clears it, and the shortcuts of the selected row's commands work.
    ///
    /// - Parameters:
    ///   - selectedRow: `nil` while the selected row is out of the list.
    ///   - spoken: What VoiceOver says of a row that the keys lead to.
    ///   - toggle: Opens or closes a row.
    func keyboardCommands(
        for selection: TableSelection,
        selectedRow: AnyHashable?,
        outline: @escaping () -> TableOutline,
        spoken: @escaping (AnyHashable) -> String?,
        toggle: @escaping (AnyHashable) -> Void = { _ in }
    ) -> some View {
        modifier(SelectionKeyboardCommands(
            selection: selection, selectedRow: selectedRow, outline: outline, spoken: spoken, toggle: toggle
        ))
    }
}

private struct SelectionKeyboardCommands: ViewModifier {
    @Environment(\.theme) private var theme
    @Environment(\.pageScroll) private var pageScroll
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @Namespace private var list
    /// False until the keyboard is used here, because a window may give the list the focus on its own.
    @State private var showsFocus = false
    @State private var stepCount = 0
    let selection: TableSelection
    let selectedRow: AnyHashable?
    let outline: () -> TableOutline
    let spoken: (AnyHashable) -> String?
    let toggle: (AnyHashable) -> Void

    func body(content: Content) -> some View {
        content
            .focusable()
            .focused(selection.focus)
            .focusEffectDisabled()
            .overlay {
                // A selected row shows the focus itself.
                if selection.isFocused, showsFocus, selectedRow == nil {
                    RoundedRectangle(cornerRadius: theme.metrics.cardRadius)
                        .strokeBorder(theme.palette.action, lineWidth: 2)
                        .padding(-4)
                        .allowsHitTesting(false)
                }
            }
            .id(list)
            .onKeyPress(phases: [.down, .repeat], action: respond)
            .onChange(of: selection.isFocused) { _, isFocused in
                // Other keys lead here too, such as the one that switches pages, and must not scroll the page.
                guard isFocused, NSApplication.shared.currentEvent?.isTab == true else { return }
                showsFocus = true
                if let selectedRow {
                    pageScroll?.scrollTo(selectedRow)
                } else {
                    pageScroll?.scrollTo(list, anchor: .top)
                }
            }
            // Waits for the list to be drawn again, so that a row the step opened is read out as open.
            .onChange(of: stepCount) {
                guard isVoiceOverOn, let selectedRow, let words = spoken(selectedRow) else { return }
                AccessibilityNotification.Announcement(words).post()
            }
    }

    private func respond(to press: KeyPress) -> KeyPress.Result {
        guard moveSelection(with: press) || performCommand(for: press) else { return .ignored }
        showsFocus = true
        return .handled
    }

    private func moveSelection(with press: KeyPress) -> Bool {
        guard press.modifiers.isDisjoint(with: [.command, .option, .control, .shift]) else { return false }
        if press.key == .escape, selectedRow != nil {
            selection.row.wrappedValue = nil
            return true
        }
        guard let step = outline().step(for: press.key, from: selectedRow) else { return false }
        if let toggled = step.toggled { toggle(toggled) }
        selection.select(step.selection)
        pageScroll?.scrollTo(step.selection)
        stepCount += 1
        return true
    }

    private func performCommand(for press: KeyPress) -> Bool {
        guard press.phase == .down, let selectedRow,
              let command = selection.commands(selectedRow).command(for: press) else { return false }
        command.perform()
        return true
    }
}

private extension NSEvent {
    var isTab: Bool {
        type == .keyDown && (specialKey == .tab || specialKey == .backTab)
    }
}
