import Foundation

/// What an app or process had open at one moment.
public struct OpenFilesReport: Sendable {
    public struct Entry: Sendable {
        public let process: ProcessRecord
        public let files: OpenFiles
    }

    public let date: Date
    /// The app's main program first, then whichever has the most open.
    public let entries: [Entry]
    /// How many processes macOS says nothing about.
    public let withheldCount: Int

    public var hasEnded: Bool { entries.isEmpty && withheldCount == 0 }
}
