import SwiftUI

public struct StatusBanner: View {
    public enum Tone: Sendable {
        case good, neutral, busy, problem
        /// Something is running without doing anything.
        case idle
    }

    @Environment(\.theme) private var theme
    @Environment(\.contentScale) var scale
    let title: String
    let detail: String
    let tone: Tone
    /// Overrides the mascot that goes with the tone.
    let mascot: MascotState?
    let details: TitledAction?
    let remedy: TitledAction?

    public init(
        title: String,
        detail: String,
        tone: Tone,
        mascot: MascotState? = nil,
        details: TitledAction? = nil,
        remedy: TitledAction? = nil
    ) {
        self.title = title
        self.detail = detail
        self.tone = tone
        self.mascot = mascot
        self.details = details
        self.remedy = remedy
    }

    public var body: some View {
        AnyView(theme.statusBanner(self))
    }
}
