import Foundation

/// The column a list of apps is sorted by, and which way.
struct AppSort: Equatable {
    struct Column: Hashable, ExpressibleByStringLiteral {
        static let name: Column = "name"
        static let ranking: Column = "ranking"
        static let share: Column = "share"
        static let processor: Column = "processor"
        static let processCount: Column = "processCount"

        /// Saved in the user's settings.
        fileprivate let id: String

        init(stringLiteral id: String) { self.id = id }
    }

    static let largestFirst = AppSort(column: .ranking, order: .reverse)

    let column: Column
    let order: SortOrder

    /// The same column again turns the order around.
    func choosing(_ chosen: Column) -> AppSort {
        let isReversed = chosen == column ? order == .forward : chosen != .name
        return AppSort(column: chosen, order: isReversed ? .reverse : .forward)
    }

    /// Whichever way the figures go, equal ones are in order of name and elements without one come last.
    ///
    /// - Parameter figure: The element's figure in `column`. Not used when sorting by name.
    func sorted<Element>(
        _ elements: [Element],
        name: (Element) -> String,
        figure: (Element) -> Double?
    ) -> [Element] {
        if column == .name {
            let comparator = String.StandardComparator(.localizedStandard, order: order)
            return elements.map { (element: $0, name: name($0)) }
                .sorted { comparator.compare($0.name, $1.name) == .orderedAscending }
                .map(\.element)
        }
        // Many elements tie at zero and are compared by name, which an app has to extract from its path.
        return elements.map { (element: $0, name: name($0), figure: figure($0)) }
            .sorted { first, second in
                if first.figure == second.figure { return first.name < second.name }
                guard let figure = first.figure, let other = second.figure else { return first.figure != nil }
                return order == .forward ? figure < other : figure > other
            }
            .map(\.element)
    }
}

/// How the sort is saved: a sign for the order, then the column.
extension AppSort: RawRepresentable {
    init?(rawValue: String) {
        guard let sign = rawValue.first, "+-".contains(sign) else { return nil }
        self.init(column: Column(stringLiteral: String(rawValue.dropFirst())), order: sign == "+" ? .forward : .reverse)
    }

    var rawValue: String { (order == .forward ? "+" : "-") + column.id }
}
