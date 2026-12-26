import SwiftUI

public struct ReadingCard: View {
    public struct Fact: Identifiable {
        let label: String
        let value: String

        public var id: String { label }

        public init(_ label: String, _ value: String) {
            self.label = label
            self.value = value
        }
    }

    public struct Summary {
        let figure: Figure
        let verdict: String
        /// What is wrong, in a word or two. Nil while nothing is.
        let alert: String?
        let facts: [Fact]
        let trend: Sparkline?

        public init(
            figure: Figure,
            verdict: String,
            alert: String? = nil,
            facts: [Fact] = [],
            trend: Sparkline? = nil
        ) {
            self.figure = figure
            self.verdict = verdict
            self.alert = alert
            self.facts = facts
            self.trend = trend
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let symbol: String
    let subject: Subject
    let summary: Summary
    private let open: () -> Void

    public init(title: String, symbol: String, subject: Subject, summary: Summary, open: @escaping () -> Void) {
        self.title = title
        self.symbol = symbol
        self.subject = subject
        self.summary = summary
        self.open = open
    }

    public var body: some View {
        Button(action: open) {
            AnyView(theme.readingCard(self))
                .contentShape(.rect(cornerRadius: theme.metrics.cardRadius))
        }
        .buttonStyle(CardButtonStyle())
        .accessibilityHint("Opens the \(title) page")
    }
}
