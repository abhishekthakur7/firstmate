import Foundation
import Testing
@testable import FirstMateReadings
@testable import FirstMateInterface

struct AppSortTests {
    private let figures: KeyValuePairs<String, Double?> = [
        "Notes": nil, "mail": 2, "b/node": 0, "Zed": 0, "Chess": 0, "a/node": 0, "Books": nil, "Music": 7,
    ]

    @Test(arguments: await [
        (.largestFirst, "threads", .reverse),
        (AppSort(column: "threads", order: .reverse), .name, .forward),
    ] as [(AppSort, AppSort.Column, SortOrder)])
    func newColumnStartsInItsNaturalOrder(current: AppSort, chosen: AppSort.Column, expected: SortOrder) {
        #expect(current.choosing(chosen) == AppSort(column: chosen, order: expected))
    }

    @Test(arguments: await [
        ("threads", .reverse, .forward), (.name, .forward, .reverse),
    ] as [(AppSort.Column, SortOrder, SortOrder)])
    func choosingSameColumnTurnsOrderAround(column: AppSort.Column, order: SortOrder, expected: SortOrder) {
        #expect(AppSort(column: column, order: order).choosing(column) == AppSort(column: column, order: expected))
    }

    @Test(arguments: await [
        (.largestFirst, ["Music", "mail", "Chess", "Zed", "a/node", "b/node", "Books", "Notes"]),
        (
            AppSort(column: .ranking, order: .forward),
            ["Chess", "Zed", "a/node", "b/node", "mail", "Music", "Books", "Notes"]
        ),
    ] as [(AppSort, [String])])
    func tiesGoByNameAndPathAndMissingFiguresComeLastEitherWay(sort: AppSort, expected: [String]) {
        #expect(paths(sortedBy: sort) == expected)
    }

    @Test(arguments: [
        (.forward, ["Books", "Chess", "mail", "Music", "a/node", "b/node", "Notes", "Zed"]),
        (.reverse, ["Zed", "Notes", "a/node", "b/node", "Music", "mail", "Chess", "Books"]),
    ] as [(SortOrder, [String])])
    func namesSortWithoutRegardToCaseOrFigures(order: SortOrder, expected: [String]) {
        #expect(paths(sortedBy: AppSort(column: .name, order: order)) == expected)
    }

    @Test(arguments: await [AppSort.largestFirst, AppSort(column: "threads", order: .forward)])
    func savedSortIsRestored(sort: AppSort) {
        #expect(AppSort(rawValue: sort.rawValue) == sort)
    }

    private func paths(sortedBy sort: AppSort) -> [String] {
        let apps = figures.map { path, percent in
            AppUsage(
                app: .tool(executablePath: path),
                processes: [],
                total: percent.map { .measured(CPUFigures(percent: $0, time: 0, threads: nil)) }
                    ?? .unavailable(.sourceNotReady)
            )
        }
        return sort.sorted(apps, name: \.app.name) { $0.total.value?.percent }.map(\.app.path)
    }
}
