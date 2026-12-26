public enum ProcessRole: Sendable {
    case main
    case content
    case graphics
    case network
    case extensions
    case crashReporter
    case commandLine

    public init?(of process: ProcessRecord, in app: AppIdentity) {
        let name = process.name
        if name.contains("(Renderer)") || name.hasSuffix("WebKit.WebContent") {
            self = .content
        } else if name.contains("(GPU)") || name.hasSuffix("WebKit.GPU") {
            self = .graphics
        } else if name.hasSuffix("WebKit.Networking") {
            self = .network
        } else if name.contains("(Plugin)") {
            self = .extensions
        } else if name.contains("crashpad") {
            self = .crashReporter
        } else if case .application(let bundlePath) = app {
            if process.isMainProgram(ofBundle: bundlePath) {
                self = .main
            } else if !process.executablePath.hasPrefix(bundlePath + "/") {
                self = .commandLine
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
}
