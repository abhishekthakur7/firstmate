import Foundation
import Testing
@testable import FirstMateDesign

struct MascotPerformanceTests {
    private static let acts = MascotState.allCases.map(MascotAct.state) + [.ready, .salute, .hello]
    private let began = Date(timeIntervalSinceReferenceDate: 0)

    @Test(arguments: acts)
    func routinePhasesJoinWithoutJump(act: MascotAct) {
        let routine = act.routine
        let arrival = routine.arrivalDuration
        // The follow-through ends 0.3 s after the arrival, and the loop takes the last 4 s before quiet to die down.
        for seam in [arrival, arrival + 0.3, routine.quietTime - 4, routine.quietTime] {
            var before = routine.pose(at: seam - 0.001)
            let after = routine.pose(at: seam + 0.001)
            // These start over, and look the same at 0 and 1.
            for phase in ["hoppers.phase", "sweat", "rain.phase"] { before[phase] = after[phase] }
            #expect(before.looksLike(after, within: 0.5))
        }
    }

    @Test(arguments: acts)
    func routineRepeatsOnceQuiet(act: MascotAct) {
        let routine = act.routine
        let first = routine.pose(at: routine.quietTime)
        let again = routine.pose(at: routine.quietTime + routine.quietPeriod)
        #expect(first.looksLike(again, within: 0.01))
    }

    @Test(arguments: acts)
    func performanceMovesLessOnceQuiet(act: MascotAct) {
        let performance = MascotPerformance(act, from: began), quiet = began + act.routine.quietTime
        let lively = performance.frames(from: quiet - 14, span: 2, repeatsWhenQuiet: true, movingAtLeast: 0.3)
        let resting = performance.frames(from: quiet, span: 2, repeatsWhenQuiet: true, movingAtLeast: 0.3)
        #expect(!lively.repeats && lively.frames.count > 30)
        // A quiet loop is sampled ten times a second.
        #expect(resting.repeats && Double(resting.frames.count) <= act.routine.quietPeriod * 10 + 1)
    }

    @Test(arguments: acts, acts)
    func changingActNeverJumpsEvenHalfwayThroughChange(from: MascotAct, to: MascotAct) {
        let change = began + 9, before = MascotPerformance(from, from: began)
        let after = before.changing(to: to, at: change)
        let halfway = change + 0.15, again = after.changing(to: from, at: halfway)
        let parts = [
            "cat.x", "cat.y", "cat.r", "head.x", "head.y", "lid.L", "boat.r", "boat.y", "sky.storm", "cheese.o",
        ]
        for part in parts {
            #expect(abs(after.pose(at: change)[part] - before.pose(at: change)[part]) < 0.001)
            #expect(abs(again.pose(at: halfway)[part] - after.pose(at: halfway)[part]) < 0.001)
        }
    }

    @Test func quietPerformanceResumesLivelyWithoutSecondArrival() {
        let hourLater = began + 3600, resumed = MascotPerformance(.state(.busy), from: began).resumed(at: hourLater)
        #expect(!resumed.frames(from: hourLater, span: 1, repeatsWhenQuiet: true, movingAtLeast: 0.3).repeats)
        let busy = MascotAct.state(.busy).routine, settled = busy.pose(at: busy.settledTime)
        #expect(resumed.pose(at: hourLater).looksLike(settled, within: 0.001))
    }

    @Test func cheeseGoesOverboardOnceItsAppHasQuit() {
        let atTheCheese = MascotPerformance(.state(.struggling), from: began).changing(to: .ready, at: began + 9)
        let pushing = atTheCheese.changing(to: .state(.happy), at: began + 12)
        // The cheese is gone 0.76 s into the happy routine, which this change enters 0.1 s in.
        #expect(pushing.pose(at: began + 12.35)["cheese.o"] == 1)
        #expect(pushing.pose(at: began + 13)["cheese.o"] == 0)
    }

    @Test(arguments: [MascotAct.ready, .salute])
    func momentReturnsToStateWithoutSecondArrival(moment: MascotAct) {
        let struggling = MascotAct.state(.struggling)
        let back = MascotPerformance(moment, from: began).changing(to: struggling, at: began + 4)
        let settled = struggling.routine.pose(at: struggling.routine.settledTime + 1)
        #expect(back.pose(at: began + 5).looksLike(settled, within: 0.001))
    }
}
