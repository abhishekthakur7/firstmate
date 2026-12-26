import Testing
@testable import FirstMateReadings

@Suite struct AppSearchTests {
    private let app = AppIdentity.application(bundlePath: "/Applications/Browser 7.app")
    private let processes = [
        process(7, at: "/Applications/Browser 7.app/Contents/MacOS/Browser"),
        process(71, at: "/Applications/Browser 7.app/Contents/Helper (Renderer)"),
    ]

    @Test func aProcessIsFoundByNameOrExactNumberAndAnAppByItsOwnName() {
        #expect(match("browser") == .app)
        #expect(match("renderer") == .processes([processes[1].id]))
        #expect(match("71") == .processes([processes[1].id]))
        #expect(match("7") == .processes([processes[0].id]))
        #expect(match("1") == nil)
        #expect(AppSearch("  ") == nil)
    }

    private func match(_ query: String) -> AppSearch.Match? {
        AppSearch(query)?.match(app, processes: processes)
    }
}
