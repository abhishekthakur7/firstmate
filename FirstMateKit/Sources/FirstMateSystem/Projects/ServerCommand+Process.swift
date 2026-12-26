import Darwin
import FirstMateReadings
import Foundation

extension ServerCommand {
    /// `nil` for processes of other users.
    init?(ofProcess pid: Int32) {
        guard
            let buffer: [UInt8] = Sysctl.array(for: [CTL_KERN, KERN_PROCARGS2, pid]),
            buffer.count > MemoryLayout<Int32>.size
        else { return nil }

        // The buffer holds the number of arguments, the program's path, padding, the arguments and then the
        // environment. Arguments that a process has blanked out still count towards the number, so dropping
        // empty ones while splitting would read into the environment.
        let count = max(0, Int(buffer.withUnsafeBytes { $0.loadUnaligned(as: Int32.self) }))
        let afterPath = buffer[MemoryLayout<Int32>.size...].drop { $0 != 0 }.drop { $0 == 0 }
        let arguments = afterPath.split(separator: 0, maxSplits: count, omittingEmptySubsequences: false)
        self.init(
            arguments: arguments.prefix(count)
                .map { String(decoding: $0, as: UTF8.self).trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
        )
    }
}
