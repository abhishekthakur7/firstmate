import SwiftUI

public struct GlanceRow: View {
    @Environment(\.theme) private var theme
    let name: String
    let symbol: String
    let subject: Subject
    let value: String
    let remark: String
    let isProblem: Bool
    let trend: Sparkline
    let isFirst: Bool

    public init(
        name: String,
        symbol: String,
        subject: Subject,
        value: String,
        remark: String,
        isProblem: Bool,
        trend: Sparkline,
        isFirst: Bool
    ) {
        self.name = name
        self.symbol = symbol
        self.subject = subject
        self.value = value
        self.remark = remark
        self.isProblem = isProblem
        self.trend = trend
        self.isFirst = isFirst
    }

    public var body: some View {
        AnyView(theme.glanceRow(self)).accessibilityElement(children: .combine)
    }
}
