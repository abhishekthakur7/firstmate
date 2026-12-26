import FirstMateReadings
import Foundation

public struct PauseJournalFile: PauseJournal {
    private let file: URL

    public init(folder: URL) {
        file = folder.appending(path: "paused-processes.json")
    }

    public func read() -> Set<ProcessIdentity> {
        guard let data = try? Data(contentsOf: file) else { return [] }
        return (try? JSONDecoder().decode(Set<ProcessIdentity>.self, from: data)) ?? []
    }

    public func write(_ paused: Set<ProcessIdentity>) {
        guard !paused.isEmpty else {
            try? FileManager.default.removeItem(at: file)
            return
        }
        try? FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try? JSONEncoder().encode(paused).write(to: file, options: .atomic)
    }
}
