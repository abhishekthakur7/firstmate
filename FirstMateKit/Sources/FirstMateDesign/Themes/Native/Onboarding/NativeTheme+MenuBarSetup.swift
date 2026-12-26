import SwiftUI

extension NativeTheme {
    func menuBarSetup(_ content: MenuBarSetup) -> some View {
        VStack(spacing: 14) {
            content.strip
                .background(.regularMaterial, in: .rect(cornerRadius: 9))
                .padding(16)
                .background(LinearGradient(
                    colors: [
                        Color(light: 0xA9CDF5, dark: 0x27466B), Color(light: 0xDCCBE8, dark: 0x4A3B63),
                        Color(light: 0xF8C7A8, dark: 0x6B4636),
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .clipShape(.rect(cornerRadius: metrics.cardRadius))
            VStack(alignment: .leading, spacing: 12) {
                content.styles
                palette.line.frame(height: 1)
                Text("Readings").font(typography.body)
                content.readings
            }
            .padding(14)
            .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
        }
    }
}
