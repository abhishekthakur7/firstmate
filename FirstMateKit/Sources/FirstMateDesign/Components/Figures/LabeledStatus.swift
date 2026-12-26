import SwiftUI

public struct LabeledStatus: View {
    @Environment(\.theme) private var theme
    private let label: String
    private let status: String
    private let isProblem: Bool

    public init(_ label: String, status: String, isProblem: Bool) {
        self.label = label
        self.status = status
        self.isProblem = isProblem
    }

    public var body: some View {
        HStack(spacing: 6) {
            TermText(label).font(theme.typography.label).foregroundStyle(theme.palette.secondaryInk)
            Spacer(minLength: 4)
            HStack(spacing: 4) {
                if isProblem { Image(systemName: "exclamationmark.circle").imageScale(.small) }
                Text(status)
            }
            .font(theme.typography.labelValue)
            .foregroundStyle(isProblem ? theme.palette.problem : theme.palette.secondaryInk)
            .padding(.horizontal, 9)
            .padding(.vertical, 2)
            .background(isProblem ? theme.palette.problem.opacity(0.14) : theme.palette.well, in: .capsule)
        }
        .lineLimit(1)
        .accessibilityElement(children: .combine)
    }
}
