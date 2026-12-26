import SwiftUI

struct NativeSymbolTile: View {
    let symbol: String
    let color: Color
    let size: CGFloat
    let symbolSize: CGFloat
    let radius: CGFloat

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: symbolSize, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color, in: .rect(cornerRadius: radius))
            .accessibilityHidden(true)
    }
}
