import Testing
@testable import FirstMateDesign

@MainActor struct MenuBarPictureTests {
    @Test(arguments: [
        (.graphs, "network"), (.numbers, "network"), (.compact, "network"), (.icon, nil),
    ] as [(MenuBarDisplay, String?)])
    func soleReadingClaimsWholeItemUnlessIconStandsForIt(display: MenuBarDisplay, expected: String?) {
        let network = MenuBarReading(
            id: "network", label: "NET", value: "1", showsLabelBesideValue: true, compactValue: nil,
            widestValue: "1", widestCompactValue: "1", levels: [], isProblem: false
        )
        let picture = MenuBarPicture(readings: [network], display: display, spacing: 10, style: PebbleTheme().menuBar)
        #expect(picture.reading(at: nil) == expected)
        #expect(picture.reading(at: picture.size.width / 2) == expected)
    }
}
