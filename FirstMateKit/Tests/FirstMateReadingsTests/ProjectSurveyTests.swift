import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct ProjectSurveyTests {
    private static let home = "/Users/me"
    private static let node = "/usr/local/bin/node"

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

    @Test func withoutARepositoryTheNearestPackageCountsAndOtherwiseTheFolderItself() {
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

    @Test func leavesOutAppsServicesAndPrivateChannels() {
        let shop = "/Users/me/Work/shop"
        let projects = projects(
            [
                listening(process(10, at: "/Applications/Editor.app/Contents/MacOS/node"), on: [3000], in: shop),
                listening(process(11, at: "/usr/libexec/sharingd"), on: [5000], in: shop),
                listening(process(12, at: "/opt/homebrew/bin/redis-server"), on: [6379], in: "/opt/homebrew/var"),
                listening(process(13, at: Self.node), on: [4000], in: "/"),
                listening(process(14, at: "/Users/me/.local/bin/assistant"), on: [52000], in: shop),
                listening(process(15, at: "/opt/homebrew/bin/redis-server"), on: [6380], in: "/Users/me"),
                listening(process(16, at: Self.node), on: [49152, 52001], in: shop),
            ],
            files: [shop + "/.git", "/opt/homebrew/.git"]
        )
        #expect(projects.isEmpty)
    }

    @Test func aServerTakesInItsWorkersButNotAnotherServerItStarted() {
        let projects = projects(
            [
                listening(process(10, at: Self.node), on: [3000, 50000], in: "/Users/me/Work/shop"),
                listening(process(11, at: Self.node, parent: 10), on: [3000, 51000], in: "/Users/me/Work/shop"),
                listening(process(13, at: Self.node, parent: 12), on: [9000], in: "/Users/me/Work/shop"),
            ],
            others: [process(12, at: "/bin/sh", parent: 10), process(14, at: "/usr/local/bin/esbuild", parent: 13)]
        )
        let servers = projects.flatMap(\.servers)
        #expect(servers.map(\.ports) == [[3000, 50000], [9000]])
        #expect(servers.map { Set($0.processes.map(\.id.pid)) } == [[10, 11, 12], [13, 14]])
    }
}
