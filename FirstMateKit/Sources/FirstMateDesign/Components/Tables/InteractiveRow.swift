import SwiftUI

struct InteractiveRow<Content: View>: View {
    @Environment(\.theme) private var theme
    @State private var isHovered = false
    /// Nil for a row that cannot be acted on, such as one that only accounts for a difference.
    let id: AnyHashable?
    let label: String
    /// Read out after `label`. Has to name each figure, because the column headers are out of earshot.
    let value: String
    let selection: TableSelection
    let hoverFill: Color
    var disclosure: (title: String, toggle: () -> Void)?
    /// What a click does instead of selecting the row.
    var press: (() -> Void)?
    @ViewBuilder let content: (TableRowStatus) -> Content

    var body: some View {
        Group {
            if let id { interactive(id) } else { content(.idle).accessibilityElement(children: .ignore) }
        }
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }

    private func interactive(_ id: AnyHashable) -> some View {
        let isSelected = selection.row.wrappedValue == id
        let quick = isHovered ? selection.commands(id).first { $0.isQuick && $0.isEnabled } : nil
        let activate = {
            guard let press else { return selection.select(id) }
            press()
            selection.focus.wrappedValue = true
        }
        return content(TableRowStatus(isSelected: isSelected, quickCommand: quick))
            .background {
                RoundedRectangle(cornerRadius: theme.table.rowRadius)
                    .fill(isSelected ? theme.palette.selectedRow : isHovered ? hoverFill : .clear)
            }
            .overlay {
                if isSelected, selection.isFocused {
                    RoundedRectangle(cornerRadius: theme.table.rowRadius - 2)
                        .strokeBorder(theme.palette.selectedRowInk, lineWidth: 1.5)
                        .padding(2)
                        .allowsHitTesting(false)
                }
            }
            .contentShape(.rect)
            .onHover { isHovered = $0 }
            .onTapGesture(perform: activate)
            .simultaneousGesture(TapGesture(count: 2).onEnded { disclosure?.toggle() })
            .contextMenu {
                if press == nil {
                    RowCommands(id: id, selection: selection, disclosure: disclosure)
                    RowMenuItems(id: id, selection: selection)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction(.default, activate)
            .accessibilityActions {
                if press == nil { RowCommands(id: id, selection: selection, disclosure: disclosure) }
            }
    }
}

/// A view of its own, so that a row can redraw without looking up commands nobody has asked for.
private struct RowCommands: View {
    let id: AnyHashable
    let selection: TableSelection
    let disclosure: (title: String, toggle: () -> Void)?

    var body: some View {
        let commands = selection.commands(id)
        if let disclosure {
            Button(disclosure.title, action: disclosure.toggle)
            if !commands.isEmpty { Divider() }
        }
        ForEach(commands) { command in
            Button(command.menuTitle, action: command.perform)
                .keyboardShortcut(command.shortcut)
                .disabled(!command.isEnabled)
        }
    }
}

private struct RowMenuItems: View {
    let id: AnyHashable
    let selection: TableSelection

    var body: some View {
        let items = selection.menuItems(id)
        if !items.isEmpty {
            Divider()
            TableMenuItems(items: items)
        }
    }
}
