import SwiftUI

public struct ProjectList: View {
    public struct Project: Identifiable {
        public let id: String
        let name: String
        let detail: String
        let status: Status?
        let value: String
        let stop: Stop
        let reveal: () -> Void
        let menuItems: [TableMenuItem]
        let servers: [Server]

        public init(
            id: String,
            name: String,
            detail: String,
            status: Status?,
            value: String,
            stop: Stop,
            reveal: @escaping () -> Void,
            menuItems: [TableMenuItem],
            servers: [Server]
        ) {
            self.id = id
            self.name = name
            self.detail = detail
            self.status = status
            self.value = value
            self.stop = stop
            self.reveal = reveal
            self.menuItems = menuItems
            self.servers = servers
        }
    }

    public struct Server: Identifiable {
        public let id: AnyHashable
        let kind: String
        let subject: Subject
        let name: String
        let detail: String
        /// The tooltip over the server's name.
        let note: String
        let ports: [Port]
        let value: String
        let stop: Stop
        let menuItems: [TableMenuItem]

        public init(
            id: AnyHashable,
            kind: String,
            subject: Subject,
            name: String,
            detail: String,
            note: String,
            ports: [Port],
            value: String,
            stop: Stop,
            menuItems: [TableMenuItem]
        ) {
            self.id = id
            self.kind = kind
            self.subject = subject
            self.name = name
            self.detail = detail
            self.note = note
            self.ports = ports
            self.value = value
            self.stop = stop
            self.menuItems = menuItems
        }
    }

    public struct Port: Identifiable {
        public let id: UInt16
        /// What a click does, for VoiceOver.
        let label: String
        /// The tooltip.
        let note: String
        let perform: () -> Void
        let menuItems: [TableMenuItem]

        var title: String { ":" + String(id) }

        public init(
            _ number: UInt16,
            label: String,
            note: String,
            perform: @escaping () -> Void,
            menuItems: [TableMenuItem]
        ) {
            id = number
            self.label = label
            self.note = note
            self.perform = perform
            self.menuItems = menuItems
        }
    }

    public struct Status {
        public enum Tone: Sendable {
            case idle, working
        }

        let text: String
        let tone: Tone

        public init(_ text: String, tone: Tone) {
            self.text = text
            self.tone = tone
        }
    }

    public struct Stop {
        let title: String
        let isEnabled: Bool
        let perform: () -> Void

        public init(title: String, isEnabled: Bool, perform: @escaping () -> Void) {
            self.title = title
            self.isEnabled = isEnabled
            self.perform = perform
        }
    }

    @Environment(\.theme) private var theme
    @Environment(\.contentScale) var scale
    let projects: [Project]

    public init(_ projects: [Project]) {
        self.projects = projects
    }

    public var body: some View {
        AnyView(theme.projectList(self))
    }
}
