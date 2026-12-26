import Testing
@testable import FirstMateInterface

@Suite struct AppSortTests {
    private let rows: [(name: String, figure: Double?)] = [
        ("Notes", nil), ("mail", 2), ("Zed", 0), ("Chess", 0), ("Books", nil), ("Music", 7),
    ]

    @Test func aNewColumnStartsLargestFirstOrFromAToZAndTheSameOneTurnsAround() {
        let threads = AppSort.largestFirst.choosing("threads")
        #expect(threads == AppSort(column: "threads", order: .reverse))
        #expect(threads.choosing("threads") == AppSort(column: "threads", order: .forward))
        #expect(threads.choosing(.name) == AppSort(column: .name, order: .forward))
        #expect(threads.choosing(.name).choosing(.name) == AppSort(column: .name, order: .reverse))
    }

    @Test func tiesGoByNameAndMissingFiguresComeLastEitherWay() {
        #expect(names(sortedBy: .largestFirst) == ["Music", "mail", "Chess", "Zed", "Books", "Notes"])
        #expect(names(sortedBy: AppSort(column: .ranking, order: .forward))
            == ["Chess", "Zed", "mail", "Music", "Books", "Notes"])
    }

    @Test func namesSortWithoutRegardToCaseOrFigures() {
        let alphabetical = ["Books", "Chess", "mail", "Music", "Notes", "Zed"]
        #expect(names(sortedBy: AppSort(column: .name, order: .forward)) == alphabetical)
        #expect(names(sortedBy: AppSort(column: .name, order: .reverse)) == alphabetical.reversed())
    }

    @Test func aSavedSortIsRestored() {
        for sort in [AppSort.largestFirst, AppSort(column: "threads", order: .forward)] {
            #expect(AppSort(rawValue: sort.rawValue) == sort)
        }
    }

    private func names(sortedBy sort: AppSort) -> [String] {
        sort.sorted(rows, name: \.name, figure: \.figure).map(\.name)
    }
}
