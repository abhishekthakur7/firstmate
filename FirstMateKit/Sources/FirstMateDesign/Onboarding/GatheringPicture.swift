import SwiftUI

/// Many processes becoming a few apps.
public struct GatheringPicture: View {
    public struct App: Identifiable {
        let name: String
        let symbol: String
        let subject: Subject
        let processCount: Int
        let amount: String

        public var id: String { name }

        public init(name: String, symbol: String, subject: Subject, processCount: Int, amount: String) {
            self.name = name
            self.symbol = symbol
            self.subject = subject
            self.processCount = processCount
            self.amount = amount
        }
    }

    public struct Process {
        let name: String
        let amount: String
        /// Relative to the largest process, from 0 to 1.
        let size: Double

        public init(name: String, amount: String, size: Double) {
            self.name = name
            self.amount = amount
            self.size = size
        }
    }

    @Environment(\.theme) private var theme
    /// Above the processes and above the apps.
    let titles: (before: String, after: String)
    /// Some themes show only the first.
    let apps: [App]
    /// Some processes of the first app, for themes that show them by name.
    let processes: [Process]
    /// Left out by themes that have no room for it.
    let note: String

    public init(titles: (before: String, after: String), apps: [App], processes: [Process], note: String) {
        self.titles = titles
        self.apps = apps
        self.processes = processes
        self.note = note
    }

    public var body: some View {
        AnyView(theme.gathering(self))
    }
}
