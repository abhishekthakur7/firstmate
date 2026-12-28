import Testing
@testable import FirstMateReadings

struct AppSearchTests {
    private static let browser = process(7, at: "/Applications/Browser 7.app/Contents/MacOS/Browser")
    private static let renderer = process(71, at: "/Applications/Browser 7.app/Contents/Helper (Renderer)")

    @Test(arguments: [
        ("browser", .app),
        ("renderer", .processes([renderer.id])),
        ("71", .processes([renderer.id])),
        // The app's name has a 7 too, but a process number comes first.
        ("7", .processes([browser.id])),
        // Part of a process number does not count.
        ("1", nil),
    ] as [(String, AppSearch.Match?)])
    func queryMatchesAppNameProcessNameOrExactNumber(query: String, expected: AppSearch.Match?) {
        let app = AppIdentity.application(bundlePath: "/Applications/Browser 7.app")
        #expect(AppSearch(query)?.match(app, processes: [Self.browser, Self.renderer]) == expected)
    }

    @Test func blankTextIsNotASearch() {
        #expect(AppSearch("  ") == nil)
    }
}
