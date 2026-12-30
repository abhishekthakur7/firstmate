import SwiftUI

extension NativeTheme {
    func chartTip(_ content: ChartTip) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(content.title).foregroundStyle(palette.secondaryInk)
            ForEach(content.figures) { figure in
                HStack(spacing: 6) {
                    Circle().fill(figure.color).frame(width: 7, height: 7)
                    Text(figure.name)
                    Spacer(minLength: 16)
                    let average = figure.peak == nil ? "" : "avg ", peak = figure.peak.map { ", peak \($0)" } ?? ""
                    Text("\(average)\(Text(figure.value).fontWeight(.semibold))\(peak)")
                }
            }
        }
        .font(typography.caption)
        .fixedSize()
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background {
            RoundedRectangle(cornerRadius: 9)
                .fill(Color(light: 0xFFFFFF, dark: 0x3A3A3D))
                .shadow(color: .black.opacity(0.2), radius: 5, y: 2)
        }
    }
}
