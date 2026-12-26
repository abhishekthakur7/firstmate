import Darwin
import FirstMateReadings

public struct KernelOpenFilesLookup: OpenFilesLookup {
    public init() {}

    public func openFiles(of process: ProcessIdentity) -> OpenFilesAnswer {
        // The pid may belong to another process by now.
        guard kinfo_proc(ofProcess: process.pid)?.identity == process else { return .ended }
        guard let descriptors = FileDescriptors(of: process.pid) else { return .withheld }
        let paths = descriptors.paths
        let sockets = descriptors.sockets.compactMap(NetworkSocket.init)
        return .open(OpenFiles(
            paths: paths, sockets: sockets, otherCount: descriptors.count - paths.count - sockets.count
        ))
    }
}
