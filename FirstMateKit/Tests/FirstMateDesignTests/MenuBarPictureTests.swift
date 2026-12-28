import Testing
@testable import FirstMateDesign

@MainActor struct MenuBarPictureTests {
    @Test func aSoleReadingClaimsTheWholeItemUnlessTheIconStandsForIt() {
        let network = MenuBarReading(
            id: "network", label: "NET", value: "1", showsLabelBesideValue: true, compactValue: nil,
            widestValue: "1", widestCompactValue: "1", levels: [], isProblem: false
        )
        for display in MenuBarDisplay.allCases {
            let picture = MenuBarPicture(
                readings: [network], display: display, spacing: 10, style: PebbleTheme().menuBar
            )
            let expected = display == .icon ? nil : network.id
            #expect(picture.reading(at: nil) == expected, "\(display)")
            #expect(picture.reading(at: picture.size.width / 2) == expected, "\(display)")
        }
    }
}
