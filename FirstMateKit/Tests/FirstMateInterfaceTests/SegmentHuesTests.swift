import FirstMateReadings
import Testing
@testable import FirstMateInterface

@MainActor
struct SegmentHuesTests {
    @Test func appKeepsItsHueUnlessAnotherPrefersIt() {
        // The first and the last prefer the same hue. Those between prefer the next ones in turn.
        let apps = ["a", "b", "c", "i"].map { AppIdentity.tool(executablePath: "/opt/\($0)") }
        let alone = apps.map { SegmentHues(for: [$0]).subject(of: $0) }
        let together = SegmentHues(for: apps.reversed() + [.macOS]), hues = apps.map(together.subject)
        #expect(alone[0] == alone[3])
        #expect(Array(hues[..<3]) == Array(alone[..<3]))
        #expect(Set(hues + [together.subject(of: .macOS)]).count == 5)
    }

    @Test func appsOfTheSameNameKeepTheirHuesInAnyOrder() {
        let apps = ["/a/node", "/b/node"].map { AppIdentity.tool(executablePath: $0) }
        let hues = SegmentHues(for: apps), reordered = SegmentHues(for: apps.reversed())
        #expect(apps.map(hues.subject) == apps.map(reordered.subject))
    }
}
