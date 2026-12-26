import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct MemoryByAppCard: View {
    @Environment(\.theme) private var theme
    /// Largest first.
    let apps: [AppUsage<MemoryFigures>]
    let wording: MemoryWording

    private static let mostShown = 7

    var body: some View {
        let known = apps.compactMap { usage in usage.total.value.map { (usage: usage, footprint: $0.footprint) } }
        let sum = known.reduce(0) { $0 + $1.footprint }
        let shown = known.prefix(Self.mostShown)
        let hues = SegmentHues(for: shown.map(\.usage.app))
        let others = known.dropFirst(Self.mostShown)

        var parts = shown.map { usage, footprint in
            Breakdown.Part(
                id: usage.app,
                label: usage.app.name,
                value: usage.total.text { wording.amount($0.footprint).text },
                fraction: footprint / max(sum, 1),
                color: hues.color(of: usage.app, in: theme.palette),
                icon: usage.app.icon
            )
        }
        if !others.isEmpty {
            let rest = others.reduce(0) { $0 + $1.footprint }
            parts.append(Breakdown.Part(
                label: others.count == 1 ? "1 other" : "\(others.count) others",
                value: wording.amount(rest).text,
                fraction: rest / max(sum, 1),
                color: theme.palette.track
            ))
        }
        return Card(wording.byAppTitle, detail: wording.byAppDetail(sum: sum)) { Breakdown(parts, size: .page) }
    }
}
