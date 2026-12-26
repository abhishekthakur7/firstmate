import SwiftUI

public struct Figure: View {
    @Environment(\.theme) private var theme
    private let value: String
    private let unit: String
    private let unitFont: KeyPath<Typography, Font>
    private let remark: String?

    public init(percent: Double, remark: String? = nil) {
        value = percent.formatted(.number.precision(.fractionLength(0)))
        unit = "%"
        unitFont = \.percentSign
        self.remark = remark
    }

    public init(_ value: String, unit: String = "", remark: String? = nil) {
        self.value = value
        self.unit = unit
        unitFont = \.figureUnit
        self.remark = remark
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(Text(value).font(theme.typography.figure))\(Text(unit).font(theme.typography[keyPath: unitFont]))")
                .lineLimit(1)
            if let remark {
                Text(remark)
                    .font(theme.typography.label)
                    .foregroundStyle(theme.palette.secondaryInk)
            }
        }
    }
}
