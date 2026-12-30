import FirstMateDesign
import Testing
@testable import FirstMateInterface

struct MenuBarArrangementTests {
    @Test(arguments: [
        (.separate, .numbers, ["cpu", "memory"], ["cpu", "memory"]),
        // Still the item it was beside others, so that it keeps its place.
        (.separate, .numbers, ["cpu"], ["cpu"]),
        (.separate, .numbers, [], [nil]),
        (.separate, .icon, ["cpu", "memory"], [nil]),
        (.together, .numbers, ["cpu", "memory"], [nil]),
    ] as [(MenuBarArrangement, MenuBarDisplay, [String], [String?])])
    func onlySeparateItemsAreNamedAfterTheirReading(
        arrangement: MenuBarArrangement, display: MenuBarDisplay, readings: [String], names: [String?]
    ) {
        let items = arrangement.items(for: readings.map(reading), display: display)
        #expect(items.map(\.name) == names)
        #expect(items.flatMap(\.readings).map(\.id) == readings)
    }

    private func reading(_ id: String) -> MenuBarReading {
        MenuBarReading(
            id: id, label: "", spokenText: "", value: "", showsLabelBesideValue: true, compactValue: nil,
            widestValue: "", widestCompactValue: "", levels: [], isProblem: false
        )
    }
}
