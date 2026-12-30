import AppKit
import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct HistorySettings: View {
    private enum Removal {
        case shortening(HistoryRetention)
        case everything
    }

    private struct SizeTrigger: Hashable {
        let revision: Int
        let isWindowVisible: Bool
    }

    @Environment(\.theme) private var theme
    @Environment(\.isWindowVisible) private var isWindowVisible
    @Environment(HistoryLibrary.self) private var history
    @State private var bytesUsed: Int?
    @State private var removal: Removal?

    var body: some View {
        SettingsSection("History", symbol: "clock", subject: .app, lines: lines)
            .task(id: SizeTrigger(revision: history.revision, isWindowVisible: isWindowVisible)) {
                while isWindowVisible, !Task.isCancelled {
                    bytesUsed = await history.bytesUsed()
                    try? await Task.sleep(for: .seconds(60))
                }
            }
            .confirmationDialog(question, isPresented: isAsking, titleVisibility: .visible, presenting: removal) { removal in
                Button(confirmation(of: removal), role: .destructive) { perform(removal) }
            } message: { removal in
                Text("\(alertsLost(by: removal)) This cannot be undone.")
            }
    }

    private var lines: [SettingsSection.Line] {
        let saving = SettingsSection.Line(
            theme.voice.pick(plain: "Remember readings", terse: "Keep history"),
            note: isSaving
                ? "Saved on this Mac, for the longer charts."
                : "Off. Charts show the last 4 minutes only, and alerts are kept only until First Mate quits."
        ) {
            Toggle("Keep history", isOn: Binding { isSaving } set: { choose($0 ? .standard : .off) })
                .toggleStyle(.switch)
                .labelsHidden()
                .tint(theme.palette.action)
        }
        guard isSaving else { return [saving] }
        return [
            saving,
            .init(
                theme.voice.pick(plain: "For how long", terse: "Keep for"),
                note: "Older readings and alerts are deleted."
            ) {
                SegmentedChoice(
                    selection: Binding { history.retention } set: { choose($0) },
                    options: HistoryRetention.allCases.filter { $0 != .off }.map { .init($0, title: $0.name) }
                )
            },
            .init(
                "Space used",
                note: "\(bytesUsed.map { ByteText.storage(Double($0), decimals: 1).text } ?? "–"), in a folder on this Mac."
            ) {
                Button("Open Folder") { NSWorkspace.shared.open(history.folder) }
                    .buttonStyle(PillButtonStyle())
            },
            .init(
                theme.voice.pick(plain: "Start over", terse: "Clear history"),
                note: theme.voice.pick(
                    plain: "Clearing forgets every reading and recent alert. Your settings stay.",
                    terse: "Clearing removes every reading and recent alert but no settings. Saving continues."
                )
            ) {
                Button("Clear History…", role: .destructive) { removal = .everything }
                    .buttonStyle(PillButtonStyle())
            },
        ]
    }

    private var isSaving: Bool { history.retention != .off }

    private var isAsking: Binding<Bool> {
        Binding { removal != nil } set: { if !$0 { removal = nil } }
    }

    private func choose(_ retention: HistoryRetention) {
        if retention.span < history.retention.span {
            removal = .shortening(retention)
        } else {
            history.keep(for: retention)
        }
    }

    private func perform(_ removal: Removal) {
        switch removal {
        case .shortening(let retention): history.keep(for: retention)
        case .everything: history.clear()
        }
    }

    private var question: String {
        switch removal {
        case .shortening(.off): "Turn history off and delete what is saved?"
        case .shortening(let retention): "Delete readings older than \(retention.name)?"
        case .everything, nil: "Clear all saved history?"
        }
    }

    private func alertsLost(by removal: Removal) -> String {
        switch removal {
        case .shortening(.off), .everything: "The list of recent alerts is deleted too."
        case .shortening: "Alerts from before then are deleted too."
        }
    }

    private func confirmation(of removal: Removal) -> String {
        switch removal {
        case .shortening(.off): "Turn Off and Delete"
        case .shortening: "Delete Older Readings"
        case .everything: "Clear History"
        }
    }
}
