import Foundation
import Testing
@testable import FirstMateDesign

struct MascotMomentTests {
    private static let now = Date(timeIntervalSinceReferenceDate: 0)

    @Test(arguments: [
        (.aboutToQuit, 60, .aboutToQuit), (nil, 0, nil),
    ] as [(MascotMoment?, TimeInterval, MascotMoment?)])
    func aboutToQuitLastsUntilWithdrawn(requested: MascotMoment?, secondsLater: TimeInterval, expected: MascotMoment?) {
        let date = Self.now + secondsLater
        #expect(MascotMoment.next(after: .aboutToQuit, requested: requested, at: date) == expected)
    }

    @Test(arguments: [(1, .quit(now)), (60, .aboutToQuit)] as [(TimeInterval, MascotMoment)])
    func aboutToQuitWaitsForAnswerBeforeIt(secondsLater: TimeInterval, expected: MascotMoment) {
        let date = Self.now + secondsLater
        #expect(MascotMoment.next(after: .quit(Self.now), requested: .aboutToQuit, at: date) == expected)
    }

    @Test(arguments: [.aboutToQuit, .alertDismissed(now - 1)] as [MascotMoment])
    func quitIsAnsweredAtOnce(current: MascotMoment) {
        let quit = MascotMoment.quit(Self.now)
        #expect(MascotMoment.next(after: current, requested: quit, at: Self.now) == quit)
    }

    @Test func momentLongPastIsIgnored() {
        #expect(MascotMoment.next(after: nil, requested: .alertDismissed(Self.now), at: Self.now + 60) == nil)
    }
}
