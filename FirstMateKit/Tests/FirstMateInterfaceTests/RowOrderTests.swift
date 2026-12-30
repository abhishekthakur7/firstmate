@testable import FirstMateInterface
@testable import FirstMateReadings
import Testing

struct RowOrderTests {
    @Test(arguments: [
        ("CBA", "ABC"),
        ("FEDCB", "FBCDE"),
        ("GFEDCBA", "ABCDEGF"),
        ("GFDB", "GBFD"),
        ("FA", "AF"),
    ])
    func newcomersTakeThePlacesOfThoseThatAreGone(largestFirst: String, expected: String) {
        let held = RowOrder(of: apps("ABCDE"), sortedProcesses: \.processes)
        #expect(held.sorted(apps(largestFirst)).map(\.app) == apps(expected).map(\.app))
    }

    private func apps(_ names: String) -> [AppUsage<CPUFigures>] {
        names.map {
            AppUsage(app: .tool(executablePath: String($0)), processes: [], total: .unavailable(.sourceNotReady))
        }
    }
}
