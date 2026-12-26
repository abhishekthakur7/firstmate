import Foundation

public struct ProcessRecord: Sendable, Identifiable {
    public let id: ProcessIdentity
    public let parent: Int32
    /// The process macOS holds responsible for this one. `nil` for processes owned by other users.
    public let responsible: Int32?
    public let coalition: CoalitionID?
    public let name: String
    public let executablePath: String
    /// The owner judged by this process's path alone. Stored because finding it means searching the path, and a
    /// record is reused by many censuses.
    let standaloneOwner: AppIdentity

    public init(
        id: ProcessIdentity,
        parent: Int32,
        responsible: Int32?,
        coalition: CoalitionID?,
        name: String,
        executablePath: String
    ) {
        self.id = id
        self.parent = parent
        self.responsible = responsible
        self.coalition = coalition
        self.name = name
        self.executablePath = executablePath
        standaloneOwner = AppIdentity(executablePath: executablePath)
    }

    func isMainProgram(ofBundle bundlePath: String) -> Bool {
        executablePath.hasPrefix(bundlePath + "/Contents/MacOS/")
    }
}
