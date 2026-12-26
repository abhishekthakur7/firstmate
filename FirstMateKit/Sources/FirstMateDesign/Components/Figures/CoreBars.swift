import SwiftUI

public struct CoreBars: View {
    public struct Group: Identifiable {
        public let id: Int
        let color: Color
        /// From 0 to 1.
        let levels: [Double]

        public init(id: Int, color: Color, levels: [Double]) {
            self.id = id
            self.color = color
            self.levels = levels
        }
    }

    @Environment(\.theme) private var theme
    private let groups: [Group]

    public init(_ groups: [Group]) {
        self.groups = groups
    }

    public var body: some View {
        Canvas { context, size in
            let metrics = theme.metrics
            let count = CGFloat(groups.reduce(0) { $0 + $1.levels.count })
            let groupGap: CGFloat = 8
            let gaps = metrics.coreBarSpacing * (count - 1) + groupGap * CGFloat(groups.count - 1)
            let width = max(1, (size.width - gaps) / count)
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
                    x += width + metrics.coreBarSpacing
                }
                x += groupGap
            }
        }
        .frame(height: 58)
        .accessibilityHidden(true)
    }
}
