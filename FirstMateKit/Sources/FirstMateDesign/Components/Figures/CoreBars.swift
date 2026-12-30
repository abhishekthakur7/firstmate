import SwiftUI

public struct CoreBars: View {
    public struct Group: Identifiable {
        public let id: Int
        let name: String
        let color: Color
        /// From 0 to 1.
        let levels: [Double]

        public init(id: Int, name: String, color: Color, levels: [Double]) {
            self.id = id
            self.name = name
            self.color = color
            self.levels = levels
        }
    }

    private static let groupGap: CGFloat = 8
    private static let narrowestBar: CGFloat = 3

    @Environment(\.theme) private var theme
    private let groups: [Group]

    public init(_ groups: [Group]) {
        self.groups = groups
    }

    public var body: some View {
        Canvas { context, size in
            let metrics = theme.metrics
            let count = CGFloat(groups.reduce(0) { $0 + $1.levels.count })
            let widestGaps = metrics.coreBarSpacing * (count - 1) + Self.groupGap * CGFloat(groups.count - 1)
            // With many cores the gaps shrink first, and the bars only once there are no gaps left.
            let gapScale = min(max((size.width - Self.narrowestBar * count) / widestGaps, 0), 1)
            let width = (size.width - widestGaps * gapScale) / count
            var x: CGFloat = 0
            for group in groups {
                for level in group.levels {
                    let bar = CGRect(x: x, y: 0, width: width, height: size.height)
                    let outline = Path(roundedRect: bar, cornerRadius: metrics.coreBarRadius)
                    context.fill(outline, with: .color(theme.palette.track))
                    let height = size.height * min(max(level, 0), 1)
                    let filled = CGRect(x: x, y: size.height - height, width: width, height: height)
                    context.drawLayer { layer in
                        layer.clip(to: outline)
                        let radius = min(metrics.coreBarRadius, height / 2)
                        layer.fill(Path(roundedRect: filled, cornerRadius: radius), with: .color(group.color))
                    }
                    x += width + metrics.coreBarSpacing * gapScale
                }
                x += Self.groupGap * gapScale
            }
        }
        .frame(height: 58)
        .accessibilityElement()
        .accessibilityLabel("Load of each core")
        .accessibilityValue(groups.map(\.spokenLevels).joined(separator: "; "))
    }
}

extension CoreBars.Group {
    fileprivate var spokenLevels: String {
        let percentages = levels.map { ($0 * 100).formatted(.number.precision(.fractionLength(0))) }
        return "\(name): \(percentages.joined(separator: ", ")) percent"
    }
}
