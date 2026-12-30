import SwiftUI
import Testing
@testable import FirstMateDesign

@MainActor
struct TableOutlineTests {
    private let outline = TableOutline(lines: [
        .init(id: "Mail", kind: .closed),
        .init(id: "Safari", kind: .open),
        .init(id: "helper", parent: "Safari"),
        .init(id: "others", parent: "Safari", kind: .more),
    ])

    @Test(arguments: [
        (nil, .downArrow, "Mail"), (nil, .upArrow, "others"),
        ("Safari", .downArrow, "helper"), ("Safari", .upArrow, "Mail"),
        ("Mail", .upArrow, "Mail"), ("others", .downArrow, "others"),
    ] as [(String?, KeyEquivalent, String)])
    func upAndDownMoveThroughTheRowsOnShow(from: String?, key: KeyEquivalent, to: String) {
        #expect(step(key, from: from) == .init(selection: to))
    }

    @Test func leftAndRightCloseAndOpenAnApp() {
        #expect(step(.rightArrow, from: "Mail") == .init(selection: "Mail", toggled: "Mail"))
        #expect(step(.rightArrow, from: "Safari") == .init(selection: "Safari"))
        #expect(step(.leftArrow, from: "Safari") == .init(selection: "Safari", toggled: "Safari"))
    }

    @Test func leftOnAProcessLeadsToItsApp() {
        #expect(step(.leftArrow, from: "helper") == .init(selection: "Safari"))
    }

    @Test func revealingMoreLeavesTheSelectionJustBeforeWhatIsNew() {
        #expect(step(.space, from: "others") == .init(selection: "helper", toggled: "others"))
    }

    private func step(_ key: KeyEquivalent, from selected: String?) -> TableOutline.Step? {
        outline.step(for: key, from: selected.map { AnyHashable($0) })
    }
}
