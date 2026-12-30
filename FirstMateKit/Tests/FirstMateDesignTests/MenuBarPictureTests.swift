import Testing
@testable import FirstMateDesign

@MainActor struct MenuBarPictureTests {
    @Test(arguments: [
        (.graphs, "network"), (.numbers, "network"), (.compact, "network"), (.icon, nil),
    ] as [(MenuBarDisplay, String?)])
    func soleReadingClaimsWholeItemUnlessIconStandsForIt(display: MenuBarDisplay, expected: String?) {
        let picture = MenuBarPicture(readings: [reading()], display: display, spacing: 10, style: PebbleTheme().menuBar)
        #expect(picture.reading(at: nil) == expected)
        #expect(picture.reading(at: picture.size.width / 2) == expected)
    }

    @Test(arguments: [
        (.graphs, [false, false, true]), (.numbers, [true, false, false]), (.compact, [false, true, false]),
        (.icon, [false, false, false]),
    ] as [(MenuBarDisplay, [Bool])])
    func onlyWhatStyleDrawsChangesTheLook(display: MenuBarDisplay, expected: [Bool]) {
        let changed = [reading(value: "2"), reading(compactValue: "2"), reading(levels: [0.5])]
        #expect(changed.map { !$0.looksLike(reading(), in: display) } == expected)
        #expect(!reading(isProblem: true).looksLike(reading(), in: display))
    }

    private func reading(
        value: String = "1", compactValue: String = "1", levels: [Double] = [], isProblem: Bool = false
    ) -> MenuBarReading {
        MenuBarReading(
            id: "network", label: "NET", spokenText: "", value: value, showsLabelBesideValue: true,
            compactValue: compactValue, widestValue: "1", widestCompactValue: "1", levels: levels, isProblem: isProblem
        )
    }
}
