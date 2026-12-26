import SwiftUI

struct InteractiveRow<Content: View>: View {
    @Environment(\.theme) private var theme
    @State private var isHovered = false
    /// Nil for a row that cannot be acted on, such as one that sums up others.
    let id: AnyHashable?
    let selection: TableSelection
    let hoverFill: Color
    var disclosure: (title: String, toggle: () -> Void)?
    @ViewBuilder let content: (TableRowStatus) -> Content

    var body: some View {
        if let id { interactive(id) } else { content(.idle) }
    }

    private func interactive(_ id: AnyHashable) -> some View {
        let commands = selection.commands(id)
        let isSelected = selection.row.wrappedValue == id
        let quick = isHovered ? commands.first { $0.isQuick && $0.isEnabled } : nil
        return content(TableRowStatus(isSelected: isSelected, quickCommand: quick))
            .background {
                RoundedRectangle(cornerRadius: theme.table.rowRadius)
                    .fill(isSelected ? theme.palette.action : isHovered ? hoverFill : .clear)
            }
            .contentShape(.rect)
            .onHover { isHovered = $0 }
            .onTapGesture { selection.row.wrappedValue = id }
            .simultaneousGesture(TapGesture(count: 2).onEnded { disclosure?.toggle() })
            .contextMenu {
                menu(commands)
                let items = selection.menuItems(id)
                if !items.isEmpty {
                    Divider()
                    TableMenuItems(items: items)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { selection.row.wrappedValue = id }
            .accessibilityActions { menu(commands) }
    }

    @ViewBuilder private func menu(_ commands: [TableCommand]) -> some View {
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
