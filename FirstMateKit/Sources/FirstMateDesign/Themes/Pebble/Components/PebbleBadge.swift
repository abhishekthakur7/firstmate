import SwiftUI

struct PebbleBadge: View {
    let symbol: String
    let color: Color
    let size: CGFloat

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.45, weight: .medium))
            .foregroundStyle(color)
            .frame(width: size, height: size * 0.95)
            .background(color.opacity(0.18), in: .ellipse)
    }
}
