/// Apps by their average use over some samples, highest first. Apps that used nothing are left out.
public struct AppRanking: Sendable {
    public struct Entry: Sendable, Identifiable {
        public let app: AppIdentity
        public let average: Double

        public var id: AppIdentity { app }
    }

    public let entries: [Entry]

    /// macOS is passed over, because nobody can quit it and most of its work is on behalf of apps.
    public var leader: Entry? { entries.first { $0.app != .macOS } }

    public init(of samples: [ReadingSample]) {
        var totals: [AppIdentity: Double] = [:]
        for sample in samples {
            totals.merge(sample.figuresByApp.mapValues { $0 * Double(sample.count) }, uniquingKeysWith: +)
        }
        let count = samples.reduce(0) { $0 + $1.count }
        entries = totals.filter { $0.value > 0 }
            .map { Entry(app: $0.key, average: $0.value / Double(count)) }
            .sorted { first, second in
                if first.average != second.average { return first.average > second.average }
                return (first.app.name, first.app.path) < (second.app.name, second.app.path)
            }
    }
}
