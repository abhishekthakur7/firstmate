import SwiftUI

/// One step of the welcome. The theme draws the window around it, its picture and its buttons.
public struct OnboardingShell: View {
    public enum Scene {
        case greeting
        /// Asks the user to choose or answer something.
        case task
        /// Gives all the room to its content.
        case showcase
        case farewell
    }

    public struct Fact: Identifiable {
        let title: String
        let text: String
        let symbol: String
        let subject: Subject

        public var id: String { title }

        public init(title: String, text: String, symbol: String, subject: Subject) {
            self.title = title
            self.text = text
            self.symbol = symbol
            self.subject = subject
        }
    }

    @Environment(\.theme) private var theme
    let scene: Scene
    let title: String
    let detail: String
    /// What First Mate does. Only some themes show it, in the greeting.
    let facts: [Fact]
    let progress: (step: Int, count: Int)
    let back: TitledAction?
    let skip: TitledAction?
    let next: TitledAction
    let content: AnyView

    public init(
        scene: Scene,
        title: String,
        detail: String,
        facts: [Fact] = [],
        progress: (step: Int, count: Int),
        back: TitledAction?,
        skip: TitledAction?,
        next: TitledAction,
        @ViewBuilder content: () -> some View
    ) {
        self.scene = scene
        self.title = title
        self.detail = detail
        self.facts = facts
        self.progress = progress
        self.back = back
        self.skip = skip
        self.next = next
        self.content = AnyView(content())
    }

    public var body: some View {
        AnyView(theme.onboarding(self))
            // The same in every theme, so that the buttons stay put while the user tries themes.
            .frame(width: 700, height: 590)
            .background(theme.palette.page)
            .font(theme.typography.body)
            .foregroundStyle(theme.palette.ink)
            .tint(theme.palette.action)
    }
}
