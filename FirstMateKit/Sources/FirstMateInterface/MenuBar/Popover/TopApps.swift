import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct TopApps<Figures: Summable>: View {
    @Environment(\.theme) private var theme
    @Environment(ActionFlow.self) private var actions
    @Environment(LiveReading<ResponsivenessReading>.self) private var responsiveness
    @AppStorage(MacOSListing.key) private var listsMacOS = MacOSListing.isOnAtFirst
    @State private var heldOrder: RowOrder?
    let title: String
    /// Largest first.
    let apps: [AppUsage<Figures>]
    var count = 5
    /// Apps at zero are left out, except those with a badge: a paused app uses no processor time and has to stay
    /// in the list to be resumed, and one that does not respond may use none either.
    let value: (Figures) -> Double
    let text: (Figures) -> String

    var body: some View {
        let shown = shown
        LeadingApps(
            title: title,
            apps: shown.map { usage in
                LeadingApps.App(
                    id: usage.app,
                    icon: usage.app.icon,
                    name: usage.app.name,
                    badge: badge(for: ActionTarget(usage)),
                    count: usage.processes.count.formatted(),
                    value: usage.total.text(text)
                )
            },
            emptyText: theme.voice.pick(plain: "No app is using it right now.", terse: "None"),
            commands: { id in
                let target = usage(of: id).map { ActionTarget($0) }
                return actions.commands(
                    for: target, isUnresponsive: target.map(responsiveness.isUnresponsive) ?? false
                )
            },
            menuItems: { id in
                usage(of: id).map { ActionTarget($0).menuItems(figure: $0.total.text(text)) } ?? []
            }
        )
        .holdsRowOrder($heldOrder) { RowOrder(of: shown, sortedProcesses: \.processes) }
        // An app that has joined keeps its place from then on.
        .onChange(of: shown.map(\.app)) {
            if heldOrder != nil { heldOrder = RowOrder(of: shown, sortedProcesses: \.processes) }
        }
    }

    private func badge(for target: ActionTarget) -> String? {
        actions.badge(for: target) ?? responsiveness.badge(for: target)
    }

    private func usage(of id: AnyHashable) -> AppUsage<Figures>? {
        apps.first { AnyHashable($0.app) == id }
    }

    private var shown: [AppUsage<Figures>] {
        let listed = listsMacOS ? apps : apps.filter { $0.app != .macOS }
        let leading = listed.filter { ($0.total.value.map(value) ?? 0) > 0 }.prefix(count)
        let leadingIDs = Set(leading.map(\.app))
        let badged = listed.filter { !leadingIDs.contains($0.app) && badge(for: ActionTarget($0)) != nil }.prefix(count)
        let shown = Array(leading.prefix(count - badged.count) + badged)
        // Only the order is held: an app that has just become busy has to appear.
        return heldOrder?.sorted(shown) ?? shown
    }
}
