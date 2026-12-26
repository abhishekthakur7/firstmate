import SwiftUI

extension NativeTheme {
    func temperatures(_ content: TemperatureList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.entries) { entry in
                HStack(spacing: 12) {
                    Text(entry.name).frame(width: 170, alignment: .leading)
                    MeterBar(fraction: entry.fraction, color: color(of: entry.heat), height: 6)
                    Text(entry.value).fontWeight(.semibold).monospacedDigit().frame(width: 40, alignment: .trailing)
                }
                .font(typography.body)
                .lineLimit(1)
                .frame(height: 33)
                .overlay(alignment: .top) { separator(above: entry, in: content.entries) }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func color(of heat: Heat) -> Color {
        switch heat {
        case .cool: palette.hue(of: .energy)
        case .warm: palette.hue(of: .disk)
        case .working: palette.hue(of: .gpu)
        case .hot: palette.hue(of: .sensors)
        }
    }

    func fans(_ content: FanList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.entries) { entry in
                HStack(spacing: 10) {
                    Image(systemName: "fan")
                        .foregroundStyle(palette.hue(of: .network))
                        .frame(width: 18)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(entry.name)
                        Text(entry.range).font(typography.caption).foregroundStyle(palette.secondaryInk)
                    }
                    .fixedSize()
                    MeterBar(fraction: entry.fraction, color: palette.hue(of: .network), height: 6)
                    Text("""
                    \(Text(entry.speed).fontWeight(.semibold))\
                    \(Text(entry.unit).font(typography.caption).foregroundStyle(palette.secondaryInk))
                    """)
                    .monospacedDigit()
                    .frame(width: 70, alignment: .trailing)
                }
                .font(typography.body)
                .lineLimit(1)
                .frame(height: 42)
                .overlay(alignment: .top) { separator(above: entry, in: content.entries) }
                .accessibilityElement(children: .combine)
            }
        }
    }

    func accessories(_ content: AccessoryList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.entries) { entry in
                HStack(spacing: 10) {
                    AccessoryRing(
                        entry: entry,
                        color: palette.hue(of: entry.isLow ? .gpu : .energy),
                        diameter: 25,
                        thickness: 2.5
                    )
                    Text(entry.name).frame(maxWidth: .infinity, alignment: .leading)
                    Text(entry.percentText)
                        .fontWeight(.semibold)
                        .monospacedDigit()
                        .foregroundStyle(entry.isLow ? palette.problem : palette.ink)
                }
                .font(typography.body)
                .lineLimit(1)
                .frame(height: 33)
                .overlay(alignment: .top) { separator(above: entry, in: content.entries) }
                .represents(entry)
            }
        }
    }
}
