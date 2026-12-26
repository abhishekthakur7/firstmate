import SwiftUI

struct Ring: View {
    @Environment(\.theme) private var theme
    let fraction: Double
    let color: Color
    let thickness: CGFloat

    var body: some View {
        ZStack {
            Circle().inset(by: thickness / 2).stroke(theme.palette.track, lineWidth: thickness)
            Circle().inset(by: thickness / 2)
                .trim(from: 0, to: min(max(fraction, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: thickness, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}
