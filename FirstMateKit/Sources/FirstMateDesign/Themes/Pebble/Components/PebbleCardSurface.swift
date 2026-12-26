import SwiftUI

struct PebbleCardSurface: View {
    let theme: PebbleTheme
    var radius: CGFloat?

    var body: some View {
        RoundedRectangle(cornerRadius: radius ?? theme.metrics.cardRadius)
            .fill(theme.palette.card)
            .shadow(color: Color(red: 0.37, green: 0.27, blue: 0.15).opacity(0.10), radius: 9, y: 5)
    }
}
