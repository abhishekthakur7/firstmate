import Darwin
import FirstMateReadings
import Foundation

public actor ProjectProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.projects

    private let survey = ProjectSurvey(home: NSHomeDirectory()) { access($0, F_OK) == 0 }

    public init() {}

    public func read(_ observation: ProcessObservation) -> ProjectReading? {
        let census = observation.census
        let listening = census.processes.filter(ProjectSurvey.mayBeServer).compactMap { process -> ListeningProcess? in
            let pid = process.id.pid
            let ports = ListeningPorts.of(pid)
            guard
                !ports.isEmpty,
                let folder = Self.workingFolder(of: pid),
                let command = ServerCommand(ofProcess: pid)
            else { return nil }
            return ListeningProcess(process: process, ports: ports, folder: folder, command: command)
        }
        return ProjectReading(date: census.date, projects: survey.projects(of: listening, among: census.processes))
    }

    private static func workingFolder(of pid: Int32) -> String? {
        var paths = proc_vnodepathinfo()
        let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, &paths, size) == size else { return nil }
        return withUnsafeBytes(of: paths.pvi_cdir.vip_path) { String(nullTerminated: $0) }
    }
}
