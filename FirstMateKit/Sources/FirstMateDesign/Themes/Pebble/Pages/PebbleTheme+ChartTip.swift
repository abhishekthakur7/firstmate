import SwiftUI

extension PebbleTheme {
    /// The text and page colours are swapped, so the tip stands out from the card in light and dark.
    func chartTip(_ content: ChartTip) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(content.title).fontWeight(.semibold)
            ForEach(content.figures) { figure in
                let average = figure.peak == nil ? "" : "average ", peak = figure.peak.map { ", peak \($0)" } ?? ""
                Text("\(figure.name): \(average)\(Text(figure.value).fontWeight(.semibold))\(peak)")
            }
        }
        .font(typography.label)
        .foregroundStyle(palette.page)
        .fixedSize()
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 13)
                .fill(palette.ink)
                .shadow(color: .black.opacity(0.22), radius: 8, y: 5)
        }
    }
}
