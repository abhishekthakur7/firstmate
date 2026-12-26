import SwiftUI

public struct GlanceSummary: View {
    public struct Stat: Identifiable {
        public let label: String
        public let value: String

        public var id: String { label }

        public init(_ label: String, _ value: String) {
            self.label = label
            self.value = value
        }
    }

    @Environment(\.theme) private var theme
    let value: String
    let remark: String
    let context: String
    let isProblem: Bool
    let stats: [Stat]
    /// The period that averages and sums among the stats cover.
    let statsNote: String?
    let chart: AnyView

    /// - Parameters:
    ///   - remark: What to make of the figure, in a sentence. Not every theme shows it.
    ///   - context: What the figure belongs to, such as the chip's name.
    public init(
        value: String,
        remark: String,
        context: String,
        isProblem: Bool,
        stats: [Stat],
        statsNote: String? = nil,
        @ViewBuilder chart: () -> some View
    ) {
        self.value = value
        self.remark = remark
        self.context = context
        self.isProblem = isProblem
        self.stats = stats
        self.statsNote = statsNote
        self.chart = AnyView(chart())
    }

    public var body: some View {
        AnyView(theme.glanceSummary(self))
    }
}
