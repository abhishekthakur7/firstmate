import Foundation
import Testing
@testable import FirstMateDesign

struct MascotMomentTests {
    private let now = Date(timeIntervalSinceReferenceDate: 0)

    @Test func aboutToQuitLastsUntilItIsWithdrawn() {
        #expect(MascotMoment.next(after: .aboutToQuit, requested: .aboutToQuit, at: now + 60) == .aboutToQuit)
        #expect(MascotMoment.next(after: .aboutToQuit, requested: nil, at: now) == nil)
    }

    @Test func aboutToQuitWaitsForTheAnswerBeforeIt() {
        let quit = MascotMoment.quit(now)
        #expect(MascotMoment.next(after: quit, requested: .aboutToQuit, at: now + 1) == quit)
        #expect(MascotMoment.next(after: quit, requested: .aboutToQuit, at: now + 60) == .aboutToQuit)
    }

    @Test func aQuitIsAnsweredAtOnce() {
        let quit = MascotMoment.quit(now)
        #expect(MascotMoment.next(after: .aboutToQuit, requested: quit, at: now) == quit)
        #expect(MascotMoment.next(after: .alertDismissed(now - 1), requested: quit, at: now) == quit)
    }

    @Test func aMomentLongPastIsIgnored() {
        #expect(MascotMoment.next(after: nil, requested: .alertDismissed(now), at: now + 60) == nil)
    }
}
