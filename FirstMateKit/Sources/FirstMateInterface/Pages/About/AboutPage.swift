import AppKit
import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension Page {
    public static let aboutID = "about"

    public static func about(version: String, releases: any ReleaseLookup, mac: MacDescription) -> Page {
        Page(
            id: aboutID,
            look: PageLook(title: "About", symbol: "info.circle", subject: .app),
            subtitle: { $0.pick(plain: "", terse: "Version and details") },
            placement: .footer,
            listsApps: false
        ) {
            AboutPage(version: version, releases: releases, mac: mac)
        }
    }
}

struct AboutPage: View {
    @Environment(HistoryLibrary.self) private var history
    /// Kept by the page, so that an old result is gone the next time the page opens.
    @State private var updates: UpdateCheck
    let mac: MacDescription

    init(version: String, releases: any ReleaseLookup, mac: MacDescription) {
        _updates = State(initialValue: UpdateCheck(version: version, releases: releases))
        self.mac = mac
    }

    var body: some View {
        PageLayout {
            Introduction(
                name: "First Mate",
                summary: "Tells you who’s rocking the boat.",
                version: version,
                update: update,
                story: """
                    On a ship, the first mate keeps watch and reports to the captain. Here the ship is your Mac, \
                    and the captain is you. First Mate counts every process under the app that started it, \
                    and names the app causing trouble.
                    """,
                facts: facts
            )
        }
    }

    private var version: String {
        switch updates.state {
        case .notAsked, .checking, .upToDate: "Version \(updates.version)"
        case .available: "You have version \(updates.version). The download opens in your browser."
        case .failed: "Version \(updates.version). Could not check with GitHub."
        }
    }

    private var update: UpdateAction {
        switch updates.state {
        case .notAsked: UpdateAction(.check, title: "Check for Updates", perform: check)
        case .checking: UpdateAction(.checking, title: "Checking…")
        case .upToDate: UpdateAction(.upToDate, title: "Already Up to Date", perform: check)
        case .available(let release):
            UpdateAction(.download, title: "Download Version \(release.version)") {
                NSWorkspace.shared.open(release.download)
            }
        case .failed: UpdateAction(.retry, title: "Try Again", perform: check)
        }
    }

    private func check() {
        Task { await updates.run() }
    }

    private var facts: [Introduction.Fact] {
        let retention = history.retention
        return [
            mac.model.map { .init(title: "Mac", value: $0) },
            .init(title: "Chip", value: mac.chipName),
            .init(title: "Memory", value: ByteText.memory(mac.memory, decimals: 0).text),
            .init(title: "macOS", value: mac.systemVersion),
            .init(title: "History", value: retention == .off ? "Off" : "\(retention.name), kept on this Mac"),
        ].compactMap(\.self)
    }
}
