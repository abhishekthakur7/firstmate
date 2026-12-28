import Foundation
import Testing
@testable import FirstMateReadings

struct ProjectSurveyTests {
    private static let home = "/Users/me"
    private static let node = "/usr/local/bin/node"
    private static let shop = "/Users/me/Work/shop"

    private func listening(
        _ process: ProcessRecord,
        on ports: Set<UInt16>,
        in folder: String
    ) -> ListeningProcess {
        ListeningProcess(process: process, ports: ports, folder: folder, command: ServerCommand(arguments: []))
    }

    private func projects(
        _ listening: [ListeningProcess],
        others: [ProcessRecord] = [],
        files: Set<String> = []
    ) -> [Project] {
        ProjectSurvey(home: Self.home) { files.contains($0) }
            .projects(of: listening, among: listening.map(\.process) + others)
    }

    @Test func serversOfOneRepositoryStayTogetherEvenInPackagesOfTheirOwn() {
        let projects = projects(
            [
                listening(process(10, at: Self.node), on: [3000], in: "/Users/me/Work/shop/apps/web"),
                listening(process(11, at: "/opt/homebrew/bin/python3.13"), on: [8000], in: "/Users/me/Work/shop/api"),
                listening(process(12, at: "/opt/homebrew/bin/postgres"), on: [5432], in: "/Users/me/Work/shop/.data"),
            ],
            files: ["/Users/me/Work/shop/.git", "/Users/me/Work/shop/apps/web/package.json"]
        )
        #expect(projects.map(\.folder) == ["/Users/me/Work/shop"])
        #expect(projects.first?.servers.map(\.id.pid) == [10, 11, 12])
    }

    @Test func projectWithoutRepositoryIsNearestPackageOrFolder() {
        let projects = projects(
            [
                listening(process(10, at: Self.node), on: [3000], in: "/Users/me/tools/panel/src"),
                listening(process(11, at: Self.node), on: [3001], in: "/Users/me/Downloads/page"),
            ],
            // A repository of settings in the home folder must not swallow everything below it.
            files: ["/Users/me/.git", "/Users/me/tools/panel/package.json", "/Users/me/tools/package.json"]
        )
        #expect(projects.map(\.folder) == ["/Users/me/Downloads/page", "/Users/me/tools/panel"])
    }

    @Test(arguments: [
        ("/Applications/Editor.app/Contents/MacOS/node", [3000], shop),
        ("/usr/libexec/sharingd", [5000], shop),
        // Homebrew's folder is a repository itself.
        ("/opt/homebrew/bin/redis-server", [6379], "/opt/homebrew/var"),
        (node, [4000], "/"),
        // Ports from 49152 up are ones that macOS assigned.
        ("/Users/me/.local/bin/assistant", [52000], shop),
        (node, [49152, 52001], shop),
        // Neither a language runtime nor inside a project.
        ("/opt/homebrew/bin/redis-server", [6380], home),
    ] as [(String, [UInt16], String)])
    func listenerThatIsNoDevelopmentServerIsLeftOut(program: String, ports: [UInt16], folder: String) {
        let projects = projects(
            [listening(process(10, at: program), on: Set(ports), in: folder)],
            files: [Self.shop + "/.git", "/opt/homebrew/.git"]
        )
        #expect(projects.isEmpty)
    }

    @Test func serverTakesInWorkersButNotAnotherServerItStarted() {
        // Process 11 is a worker: its only port below 49152 is one that its parent listens on too.
        let projects = projects(
            [
                listening(process(10, at: Self.node), on: [3000, 50000], in: Self.shop),
                listening(process(11, at: Self.node, parent: 10), on: [3000, 51000], in: Self.shop),
                listening(process(13, at: Self.node, parent: 12), on: [9000], in: Self.shop),
            ],
            others: [process(12, at: "/bin/sh", parent: 10), process(14, at: "/usr/local/bin/esbuild", parent: 13)]
        )
        let servers = projects.flatMap(\.servers)
        #expect(servers.map(\.ports) == [[3000, 50000], [9000]])
        #expect(servers.map { Set($0.processes.map(\.id.pid)) } == [[10, 11, 12], [13, 14]])
    }
}
