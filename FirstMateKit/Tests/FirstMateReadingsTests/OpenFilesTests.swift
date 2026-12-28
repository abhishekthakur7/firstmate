import Testing
@testable import FirstMateReadings

struct OpenFilesTests {
    private typealias Address = SocketAddress

    private static let notes = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private static let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private static let busyHelper = process(11, at: "/Applications/Notes.app/Contents/Helper")
    private static let withheld = process(12, at: "/Applications/Notes.app/Contents/Installer")
    private static let ended = process(13, at: "/Applications/Notes.app/Contents/Other")
    private static let mac = FakeMac(
        processes: [busyHelper, withheld, main],
        openPaths: [main.id: ["/a"], busyHelper.id: ["/a", "/b"]]
    )
    private static let survey = OpenFilesSurvey(lister: mac, lookup: mac)

    @Test func eachOpenPathIsListedOnceInOrder() {
        let files = OpenFiles(paths: ["/b", "/a", "/b"], sockets: [], otherCount: 0)
        #expect(files.paths == ["/a", "/b"])
    }

    @Test func socketsThatMeanTheSameAreCountedTogetherListeningFirst() {
        let server = Address(host: "17.253.144.10", port: 443)
        let sockets = [
            NetworkSocket(
                transport: .tcp, phase: .open, local: Address(host: "192.168.1.5", port: 50001), remote: server
            ),
            NetworkSocket(
                transport: .tcp, phase: .open, local: Address(host: "192.168.1.5", port: 50002), remote: server
            ),
            NetworkSocket(transport: .udp, phase: .open, local: Address(host: nil, port: 53), remote: nil),
            NetworkSocket(transport: .tcp, phase: .listening, local: Address(host: "::1", port: 3000), remote: nil),
            NetworkSocket(
                transport: .tcp, phase: .listening, local: Address(host: "127.0.0.1", port: 3000), remote: nil
            ),
        ]
        let files = OpenFiles(paths: [], sockets: sockets.compactMap(\.self), otherCount: 0)

        #expect(files.sockets.map(\.count) == [2, 1, 2])
        #expect(files.sockets.map(\.socket.purpose) == [
            .listening(port: 3000, reach: .thisMac),
            .listening(port: 53, reach: .anyDevice),
            .connected(to: server),
        ])
    }

    @Test(arguments: [(.udp, .open), (.tcp, .closing)] as [(NetworkSocket.Transport, NetworkSocket.Phase)])
    func socketsThatAreNotInUseAreLeftOut(transport: NetworkSocket.Transport, phase: NetworkSocket.Phase) {
        let unbound = Address(host: nil, port: 0)
        #expect(NetworkSocket(transport: transport, phase: phase, local: unbound, remote: nil) == nil)
    }

    @Test func reportPutsMainProgramBeforeBusierHelper() async {
        let report = await Self.survey.report(on: ActionTarget(app: Self.notes, processes: [Self.main]))
        #expect(report.entries.map(\.process.id) == [Self.main.id, Self.busyHelper.id])
    }

    @Test func reportTellsWithheldProcessesFromEndedOnes() async {
        let wholeApp = await Self.survey.report(on: ActionTarget(app: Self.notes, processes: [Self.main]))
        #expect(wholeApp.withheldCount == 1)
        let withheld = await Self.survey.report(on: ActionTarget(process: Self.withheld, of: Self.notes))
        #expect(!withheld.hasEnded)
        let ended = await Self.survey.report(on: ActionTarget(process: Self.ended, of: Self.notes))
        #expect(ended.hasEnded)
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
