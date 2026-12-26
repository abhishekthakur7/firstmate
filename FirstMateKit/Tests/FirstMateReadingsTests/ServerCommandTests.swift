import Testing
@testable import FirstMateReadings

@Suite struct ServerCommandTests {
    @Test(arguments: [
        (["node", "/w/node_modules/.bin/vite", "--port", "3000"], "vite"),
        (["node", "/w/node_modules/next/dist/bin/next", "dev"], "next dev"),
        (["node", "--import", "tsx", "/w/node_modules/@acme/server/cli.js"], "@acme/server"),
        (["next-server (v15.1.0)"], "next-server"),
        (["bun", "run", "src/index.ts"], "index.ts"),
        (["python3", "-m", "http.server", "8000"], "http.server"),
        (["python3", "manage.py", "runserver"], "manage.py runserver"),
        (["java", "-cp", "lib/a.jar", "-jar", "build/api.jar"], "api.jar"),
        (["node", "-e", "require('http')"], nil),
    ] as [([String], String?)])
    func aServerIsNamedAfterWhatItRuns(arguments: [String], title: String?) {
        #expect(ServerCommand(arguments: arguments).title(in: .node) == title)
    }

    @Test func leavesOutTheEnvironmentAShortenedTitleRunsInto() {
        let command = ServerCommand(arguments: ["next-server (", "ApiToken=secret"])
        #expect(command.text == "next-server (")
        #expect(command.title(in: .node) == "next-server")
    }
}
