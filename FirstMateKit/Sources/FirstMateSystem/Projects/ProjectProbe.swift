import Darwin
import FirstMateReadings
import Foundation

public actor ProjectProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.projects

    /// Far more than a survey needs on healthy disks, so that a reading has the servers of its own moment.
    private let surveys = LastKnown<ProjectReading>(patience: .milliseconds(500))

    public init() {}

    /// A server may work on a network drive that has stopped answering. Both asking the kernel for its folder and
    /// looking for its project then block, and until they return, this repeats the last reading under its old date.
    public func read(_ observation: ProcessObservation) async -> ProjectReading? {
        let census = observation.census
        return await surveys.current { _ in Self.reading(of: census) }
    }

    private static func reading(of census: AppCensus) -> ProjectReading {
        let listening = census.processes.filter(ProjectSurvey.mayBeServer).compactMap { process -> ListeningProcess? in
            let pid = process.id.pid
            let ports = ListeningPorts.of(pid)
            guard
                !ports.isEmpty,
                let folder = workingFolder(of: pid),
                let command = ServerCommand(ofProcess: pid)
            else { return nil }
            return ListeningProcess(process: process, ports: ports, folder: folder, command: command)
        }
        let survey = ProjectSurvey(home: NSHomeDirectory()) { access($0, F_OK) == 0 }
        return ProjectReading(date: census.date, projects: survey.projects(of: listening, among: census.processes))
    }

    private static func workingFolder(of pid: Int32) -> String? {
        var paths = proc_vnodepathinfo()
        let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, &paths, size) == size else { return nil }
        return withUnsafeBytes(of: paths.pvi_cdir.vip_path) { String(nullTerminated: $0) }
    }
}
