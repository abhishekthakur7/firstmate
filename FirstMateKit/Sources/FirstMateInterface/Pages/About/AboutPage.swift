import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension Page {
    public static let aboutID = "about"

    public static func about(version: String, mac: MacDescription) -> Page {
        Page(
            id: aboutID,
            look: PageLook(title: "About", symbol: "info.circle", subject: .app),
            subtitle: { $0.pick(plain: "", terse: "Version and details") },
            placement: .footer,
            listsApps: false
        ) {
            AboutPage(version: version, mac: mac)
        }
    }
}

struct AboutPage: View {
    @Environment(HistoryLibrary.self) private var history
    let version: String
    let mac: MacDescription

    var body: some View {
        PageLayout {
            Introduction(
                name: "First Mate",
                summary: "Tells you who's rocking the boat.",
                version: "Version \(version)",
                story: """
                    On a ship, the first mate keeps watch and reports to the captain. Here the ship is your Mac, \
                    and the captain is you. First Mate counts every process under the app that started it, \
                    and names the app causing trouble.
                    """,
                facts: facts
            )
        }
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
