import Testing
@testable import FirstMateReadings

@Suite struct OpenFilesTests {
    private typealias Address = SocketAddress

    @Test func socketsThatMeanTheSameAreCountedTogetherWithListeningOnesFirst() {
        let server = Address(host: "17.253.144.10", port: 443)
        let sockets = [
            NetworkSocket(transport: .tcp, phase: .open, local: Address(host: "192.168.1.5", port: 50001), remote: server),
            NetworkSocket(transport: .tcp, phase: .open, local: Address(host: "192.168.1.5", port: 50002), remote: server),
            NetworkSocket(transport: .udp, phase: .open, local: Address(host: nil, port: 53), remote: nil),
            NetworkSocket(transport: .tcp, phase: .listening, local: Address(host: "::1", port: 3000), remote: nil),
            NetworkSocket(transport: .tcp, phase: .listening, local: Address(host: "127.0.0.1", port: 3000), remote: nil),
        ]
        let files = OpenFiles(paths: ["/b", "/a", "/b"], sockets: sockets.compactMap(\.self), otherCount: 0)

        #expect(files.paths == ["/a", "/b"])
        #expect(files.sockets.map(\.count) == [2, 1, 2])
        #expect(files.sockets.map(\.socket.purpose) == [
            .listening(port: 3000, reach: .thisMac),
            .listening(port: 53, reach: .anyDevice),
            .connected(to: server),
        ])
    }

    @Test func socketsThatAreNotInUseAreLeftOut() {
        let unbound = Address(host: nil, port: 0)
        #expect(NetworkSocket(transport: .udp, phase: .open, local: unbound, remote: nil) == nil)
        #expect(NetworkSocket(transport: .tcp, phase: .closing, local: unbound, remote: nil) == nil)
    }

    @Test func aReportTellsWithheldProcessesFromEndedOnesAndPutsTheMainProgramFirst() async {
        let app = AppIdentity.application(bundlePath: "/Applications/Notes.app")
        let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
        let busyHelper = process(11, at: "/Applications/Notes.app/Contents/Helper")
        let withheld = process(12, at: "/Applications/Notes.app/Contents/Installer")
        let ended = process(13, at: "/Applications/Notes.app/Contents/Other")
        let mac = FakeMac(
            processes: [busyHelper, withheld, main],
            openPaths: [main.id: ["/a"], busyHelper.id: ["/a", "/b"]]
        )
        let survey = OpenFilesSurvey(lister: mac, lookup: mac)

        let whole = await survey.report(on: ActionTarget(app: app, processes: [main]))
        #expect(whole.entries.map(\.process.id) == [main.id, busyHelper.id])
        #expect(whole.withheldCount == 1)
        #expect(await survey.report(on: ActionTarget(process: withheld, of: app)).hasEnded == false)
        #expect(await survey.report(on: ActionTarget(process: ended, of: app)).hasEnded)
    }
}

private struct FakeMac: ProcessLister, OpenFilesLookup {
    let processes: [ProcessRecord]
    let openPaths: [ProcessIdentity: [String]]

    func runningProcesses() async -> [ProcessRecord] { processes }

    func openFiles(of process: ProcessIdentity) -> OpenFilesAnswer {
        openPaths[process].map { .open(OpenFiles(paths: $0, sockets: [], otherCount: 0)) } ?? .withheld
    }
}
