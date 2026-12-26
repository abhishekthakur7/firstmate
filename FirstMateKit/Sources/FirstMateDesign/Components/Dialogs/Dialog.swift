import SwiftUI

public struct Dialog: View {
    public enum Badge {
        case warning, pause
    }

    public struct Point: Identifiable {
        let symbol: String
        let text: String

        public var id: String { text }

        public init(symbol: String, text: String) {
            self.symbol = symbol
            self.text = text
        }
    }

    /// One of several things that the question is about.
    public struct Item: Identifiable {
        public let id: AnyHashable
        let title: String
        let detail: String
        let tag: String
        let value: String

        public init(id: AnyHashable, title: String, detail: String, tag: String, value: String) {
            self.id = id
            self.title = title
            self.detail = detail
            self.tag = tag
            self.value = value
        }
    }

    public struct Choice: Identifiable {
        public enum Role {
            case cancel
            case standard
            /// As likely as the standard answer, but without a key.
            case other
            case destructive
            /// A harsher way to the same end, set apart from the answers.
            case alternative
        }

        let title: String
        let role: Role
        let perform: () -> Void

        public var id: String { title }

        public init(_ title: String, role: Role, perform: @escaping () -> Void) {
            self.title = title
            self.role = role
            self.perform = perform
        }

        var shortcut: KeyboardShortcut? {
            switch role {
            case .cancel: .cancelAction
            case .standard: .defaultAction
            case .other, .destructive, .alternative: nil
            }
        }
    }

    @Environment(\.theme) private var theme
    let icon: Image
    let badge: Badge?
    let title: String
    let points: [Point]
    let items: [Item]
    let message: String
    /// Sits between the message and the buttons.
    let content: AnyView?
    let choices: [Choice]

    public init(
        icon: Image,
        badge: Badge? = nil,
        title: String,
        points: [Point] = [],
        items: [Item] = [],
        message: String,
        choices: [Choice]
    ) {
        self.icon = icon
        self.badge = badge
        self.title = title
        self.points = points
        self.items = items
        self.message = message
        self.choices = choices
        content = nil
    }

    public init(
        icon: Image,
        title: String,
        message: String,
        choices: [Choice],
        @ViewBuilder content: () -> some View
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.choices = choices
        self.content = AnyView(content())
        badge = nil
        points = []
        items = []
    }

    public var body: some View {
        AnyView(theme.dialog(self))
            .foregroundStyle(theme.palette.ink)
            .tint(theme.palette.action)
            .background(QuittableSheet())
    }

    var alternatives: [Choice] { choices.filter { $0.role == .alternative } }
    var answers: [Choice] { choices.filter { $0.role != .alternative } }
}
