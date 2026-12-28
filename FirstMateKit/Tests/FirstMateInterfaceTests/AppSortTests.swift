import Foundation
import Testing
@testable import FirstMateInterface

struct AppSortTests {
    private let rows: [(name: String, figure: Double?)] = [
        ("Notes", nil), ("mail", 2), ("Zed", 0), ("Chess", 0), ("Books", nil), ("Music", 7),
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
        (.largestFirst, ["Music", "mail", "Chess", "Zed", "Books", "Notes"]),
        (AppSort(column: .ranking, order: .forward), ["Chess", "Zed", "mail", "Music", "Books", "Notes"]),
    ] as [(AppSort, [String])])
    func tiesGoByNameAndMissingFiguresComeLastEitherWay(sort: AppSort, expected: [String]) {
        #expect(names(sortedBy: sort) == expected)
    }

    @Test(arguments: [
        (.forward, ["Books", "Chess", "mail", "Music", "Notes", "Zed"]),
        (.reverse, ["Zed", "Notes", "Music", "mail", "Chess", "Books"]),
    ] as [(SortOrder, [String])])
    func namesSortWithoutRegardToCaseOrFigures(order: SortOrder, expected: [String]) {
        #expect(names(sortedBy: AppSort(column: .name, order: order)) == expected)
    }

    @Test(arguments: await [AppSort.largestFirst, AppSort(column: "threads", order: .forward)])
    func savedSortIsRestored(sort: AppSort) {
        #expect(AppSort(rawValue: sort.rawValue) == sort)
    }

    private func names(sortedBy sort: AppSort) -> [String] {
        sort.sorted(rows, name: \.name, figure: \.figure).map(\.name)
    }
}
