/// What a process is counted toward.
public enum AppIdentity: Hashable, Codable, Sendable {
    case macOS
    case application(bundlePath: String)
    case tool(executablePath: String)

    public var name: String {
        switch self {
        case .macOS: "macOS"
        case .application(let path): String(path.fileName.dropLast(".app".count))
        case .tool(let path): path.fileName
        }
    }

    /// Tells apart apps of the same name. Empty for macOS.
    public var path: String {
        switch self {
        case .macOS: ""
        case .application(let path), .tool(let path): path
        }
    }

    init(executablePath path: String) {
        if let bundlePath = Self.outermostApp(in: path) {
            self = .application(bundlePath: bundlePath)
        } else if path.isEmpty || Self.isSystemPath(path) {
            self = .macOS
        } else {
            self = .tool(executablePath: path)
        }
    }

    private static func outermostApp(in path: String) -> String? {
        guard let marker = path.firstRange(of: ".app/") else { return nil }
        let bundle = path[..<path.index(before: marker.upperBound)]
        // Safari runs from a separate system volume, so its path contains this folder but does not start with it.
        if isSystemPath(bundle) && !bundle.contains("/System/Applications/") { return nil }
        return String(bundle)
    }

    private static func isSystemPath(_ path: some StringProtocol) -> Bool {
        if path.hasPrefix("/usr/local/") { return false }
        return ["/System/", "/usr/", "/bin/", "/sbin/", "/Library/Apple/"].contains { path.hasPrefix($0) }
    }
}
