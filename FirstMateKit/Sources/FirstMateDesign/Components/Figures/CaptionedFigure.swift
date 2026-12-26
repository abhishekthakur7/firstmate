import SwiftUI

public struct CaptionedFigure: View {
    @Environment(\.theme) private var theme
    private let value: String
    private let caption: String

    public init(_ value: String, caption: String) {
        self.value = value
        self.caption = caption
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value).font(theme.typography.sectionTitle)
            Text(caption).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
        }
        .accessibilityElement(children: .combine)
    }
}
