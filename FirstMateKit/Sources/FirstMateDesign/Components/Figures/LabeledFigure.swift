import SwiftUI

public struct LabeledFigure: View {
    @Environment(\.theme) private var theme
    private let label: String
    private let value: String
    private let marker: Color?

    public init(_ label: String, value: String, marker: Color? = nil) {
        self.label = label
        self.value = value
        self.marker = marker
    }

    public var body: some View {
        HStack(spacing: 6) {
            if let marker {
                Circle().fill(marker).frame(width: 9, height: 9)
            }
            TermText(label)
                .foregroundStyle(theme.palette.secondaryInk)
                .minimumScaleFactor(0.85)
            Spacer(minLength: 4)
            Text(value).font(theme.typography.labelValue).layoutPriority(1)
        }
        .font(theme.typography.label)
        .lineLimit(1)
        .accessibilityElement(children: .combine)
    }
}
