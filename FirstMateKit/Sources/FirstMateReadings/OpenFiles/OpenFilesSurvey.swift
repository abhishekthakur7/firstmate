/// Asks once, when the user wants to know. Nothing is kept.
public struct OpenFilesSurvey: Sendable {
    private let lister: any ProcessLister
    private let lookup: any OpenFilesLookup

    public init(lister: any ProcessLister, lookup: any OpenFilesLookup) {
        self.lister = lister
        self.lookup = lookup
    }

    public func report(on target: ActionTarget) async -> OpenFilesReport {
        let census = AppCensus(date: .now, processes: await lister.runningProcesses())
        let target = target.current(in: census)
        var entries: [OpenFilesReport.Entry] = []
        var withheldCount = 0
        for process in target.processes {
            switch lookup.openFiles(of: process.id) {
            case .open(let files): entries.append(.init(process: process, files: files))
            case .withheld: withheldCount += 1
            case .ended: break
            }
        }
        let main = Set(target.frontProcesses.map(\.id))
        func rank(_ entry: OpenFilesReport.Entry) -> (Int, Int) {
            (main.contains(entry.process.id) ? 1 : 0, entry.files.paths.count + entry.files.socketCount)
        }
        return OpenFilesReport(
            date: census.date, entries: entries.sorted { rank($0) > rank($1) }, withheldCount: withheldCount
        )
    }
}
