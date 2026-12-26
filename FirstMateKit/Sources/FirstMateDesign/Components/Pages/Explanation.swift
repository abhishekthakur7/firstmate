import SwiftUI

/// Says why part of a page cannot work yet, and offers the action that would change that.
public struct Explanation: View {
    @Environment(\.theme) private var theme
    let mascot: MascotState
    /// For themes that show a symbol instead of the mascot.
    let symbol: String
    let subject: Subject
    let title: String
    let text: String
    let action: TitledAction
    /// Where to find what the action opens.
    let hint: String?

    public init(
        mascot: MascotState,
        symbol: String,
        subject: Subject,
        title: String,
        text: String,
        action: TitledAction,
        hint: String? = nil
    ) {
        self.mascot = mascot
        self.symbol = symbol
        self.subject = subject
        self.title = title
        self.text = text
        self.action = action
        self.hint = hint
    }

    public var body: some View {
        AnyView(theme.explanation(self))
    }
}
