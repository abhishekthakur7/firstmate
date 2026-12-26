public protocol OpenFilesLookup: Sendable {
    func openFiles(of process: ProcessIdentity) -> OpenFilesAnswer
}
