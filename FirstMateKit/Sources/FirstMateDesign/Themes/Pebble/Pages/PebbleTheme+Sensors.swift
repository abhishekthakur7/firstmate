import SwiftUI

extension PebbleTheme {
    func temperatures(_ content: TemperatureList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.entries) { entry in
                HStack(spacing: 12) {
                    Text(entry.name).fontWeight(.medium).frame(width: 162, alignment: .leading)
                    MeterBar(fraction: entry.fraction, color: color(of: entry.heat), height: 10)
                    Text(entry.value).fontWeight(.semibold).monospacedDigit().frame(width: 40, alignment: .trailing)
                    Text(entry.remark)
                        .font(typography.caption)
                        .foregroundStyle(palette.secondaryInk)
                        .frame(width: 52, alignment: .leading)
                }
                .font(table.figureFont)
                .lineLimit(1)
                .frame(height: 36)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func color(of heat: Heat) -> Color {
        switch heat {
        case .cool: palette.hue(of: .cpu)
        case .warm: palette.hue(of: .memory)
        case .working: palette.hue(of: .sensors)
        case .hot: palette.problem
        }
    }

    func fans(_ content: FanList) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: min(2, content.entries.count))
        return LazyVGrid(columns: columns, spacing: 14) {
            ForEach(content.entries) { entry in
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Image(systemName: "fan")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(palette.hue(of: .network))
                            .accessibilityHidden(true)
                        Text(entry.name).font(typography.labelValue)
                    }
                    Text("""
                    \(Text(entry.speed).font(.system(size: 20, weight: .semibold, design: .rounded)))\
                    \(Text(entry.unit).font(.system(size: 13, weight: .semibold, design: .rounded)))
                    """)
                    MeterBar(fraction: entry.fraction, color: palette.hue(of: .network), height: 10)
                    Text(entry.range).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
                .lineLimit(1)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.well, in: .rect(cornerRadius: 18))
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Words go beneath the rings, where a name has the most room, but one ring alone in the middle of a card looks lost.
    func accessories(_ content: AccessoryList) -> some View {
        let isAlone = content.entries.count == 1
        let arrangement = isAlone ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 6))
        return HStack(alignment: .top, spacing: 10) {
            ForEach(content.entries) { entry in
                arrangement {
                    AccessoryRing(
                        entry: entry,
                        color: palette.hue(of: entry.isLow ? .sensors : .energy),
                        diameter: 56,
                        thickness: 6
                    )
                    VStack(alignment: isAlone ? .leading : .center, spacing: 1) {
                        Text(entry.percentText)
                            .font(typography.sectionTitle)
                            .foregroundStyle(entry.isLow ? palette.problem : palette.ink)
                        Text(entry.name)
                            .font(typography.caption)
                            .foregroundStyle(palette.secondaryInk)
                            .multilineTextAlignment(isAlone ? .leading : .center)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: isAlone ? .leading : .center)
                .represents(entry)
            }
        }
        .padding(.top, 4)
    }
}
