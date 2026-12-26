import SwiftUI

extension NativeTheme {
    func gathering(_ content: GatheringPicture) -> some View {
        VStack(spacing: 34) {
            HStack(spacing: 0) {
                Text(content.titles.before).frame(maxWidth: .infinity, alignment: .leading)
                Text(content.titles.after).frame(width: 244, alignment: .leading)
            }
            .font(typography.cardTitle)
            .foregroundStyle(palette.secondaryInk)
            .padding(.bottom, -18)
            ForEach(content.apps) { app in
                HStack(spacing: 12) {
                    ProcessSquares(count: app.processCount, color: palette.hue(of: app.subject))
                    appCard(app).frame(width: 244)
                }
            }
        }
    }

    private func appCard(_ app: GatheringPicture.App) -> some View {
        HStack(spacing: 10) {
            NativeSymbolTile(
                symbol: app.symbol, color: palette.hue(of: app.subject), size: 32, symbolSize: 16, radius: 8
            )
            VStack(alignment: .leading, spacing: 0) {
                Text(app.name).font(typography.emphasis)
                Text("\(app.processCount) processes").font(typography.caption).foregroundStyle(palette.secondaryInk)
            }
            Spacer(minLength: 0)
            Text(app.amount).font(.system(size: 15, weight: .semibold))
        }
        .lineLimit(1)
        .padding(.horizontal, 12)
        .frame(height: 56)
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
        .accessibilityElement(children: .combine)
    }
}
