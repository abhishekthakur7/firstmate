import Foundation

/// A published version of First Mate.
public struct Release: Sendable {
    public let version: String
    /// The file to install, or the release's page if it has no file.
    public let download: URL

    public init(version: String, download: URL) {
        self.version = version
        self.download = download
    }

    /// Numeric, so that 0.10.0 counts as newer than 0.9.0.
    public func isNewer(than version: String) -> Bool {
        self.version.compare(version, options: .numeric) == .orderedDescending
    }
}
