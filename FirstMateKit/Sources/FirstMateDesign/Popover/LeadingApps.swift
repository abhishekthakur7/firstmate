import SwiftUI

public struct LeadingAppContent {
    public let app: LeadingApps.App
    public let isFirst: Bool
    let status: TableRowStatus
}

public struct LeadingApps: View {
    public struct App: Identifiable {
        public let id: AnyHashable
        public let icon: Image
        public let name: String
        public let badge: String?
        public let count: String
        public let value: String

        public init(id: AnyHashable, icon: Image, name: String, badge: String?, count: String, value: String) {
            self.id = id
            self.icon = icon
            self.name = name
            self.badge = badge
            self.count = count
            self.value = value
        }
    }

    @Environment(\.theme) private var theme
    @State private var selectedApp: AnyHashable?
    private let title: String
    private let apps: [App]
    private let emptyText: String
    private let commands: (AnyHashable?) -> [TableCommand]
    private let menuItems: (AnyHashable) -> [TableMenuItem]

    public init(
        title: String,
        apps: [App],
        emptyText: String,
        commands: @escaping (AnyHashable?) -> [TableCommand],
        menuItems: @escaping (AnyHashable) -> [TableMenuItem]
    ) {
        self.title = title
        self.apps = apps
        self.emptyText = emptyText
        self.commands = commands
        self.menuItems = menuItems
    }

    public var body: some View {
        PopoverCard(title) {
            VStack(spacing: 0) {
                if apps.isEmpty {
                    Text(emptyText)
                        .font(theme.typography.label)
                        .foregroundStyle(theme.palette.secondaryInk)
                        .frame(maxWidth: .infinity, minHeight: theme.table.rowHeight, alignment: .leading)
                }
                ForEach(apps) { app in
                    InteractiveRow(
                        id: app.id,
                        selection: TableSelection(row: $selectedApp, commands: commands, menuItems: menuItems),
                        hoverFill: theme.palette.track
                    ) { status in
                        AnyView(theme.leadingApp(
                            LeadingAppContent(app: app, isFirst: app.id == apps.first?.id, status: status)
                        ))
                    }
                }
                // Undoes the inset that rows have for their selection, so that they line up with the card.
                .padding(.horizontal, -6)
            }
        }
        .keyboardCommands(selectedRow: selectedApp) { commands(visibleSelection) }
    }

    /// Nil once the selected app has dropped off the list, so that nobody quits an app they cannot see.
    private var visibleSelection: AnyHashable? {
        apps.contains { $0.id == selectedApp } ? selectedApp : nil
    }
}
