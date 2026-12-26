import Foundation

public struct AppSearch: Sendable {
    public enum Match: Equatable, Sendable {
        case app
        /// The app's own name does not match, but these processes do.
        case processes(Set<ProcessIdentity>)
    }

    private let query: String

    /// Returns `nil` for blank text.
    public init?(_ text: String) {
        query = text.trimmingCharacters(in: .whitespaces)
        if query.isEmpty { return nil }
    }

    public func match(_ app: AppIdentity, processes: [ProcessRecord]) -> Match? {
        // A process number takes precedence over an app whose name contains the same digits.
        if let pid = Int32(query), let process = processes.first(where: { $0.id.pid == pid }) {
            return .processes([process.id])
        }
        if app.name.localizedStandardContains(query) { return .app }
        let matching = processes.filter { $0.name.localizedStandardContains(query) }
        return matching.isEmpty ? nil : .processes(Set(matching.map(\.id)))
    }
}
