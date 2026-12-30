import FirstMateDesign
import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateInterface

struct ActionWordingTests {
    private static let notes = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private static let node = AppIdentity.tool(executablePath: "/opt/homebrew/bin/node")
    private static let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private static let helper = process(11, at: "/Applications/Notes.app/Contents/Helper")
    private static let tool = process(20, at: "/opt/homebrew/bin/node")

    @Test(arguments: await [
        (ActionTarget(app: notes, processes: [main, helper]), true),
        // Nothing is left that could ask.
        (ActionTarget(app: notes, processes: [helper]), false),
        (ActionTarget(app: node, processes: [tool]), false),
        (ActionTarget(process: helper, of: notes), false),
        (ActionTarget(process: main, of: notes), true),
    ] as [(ActionTarget, Bool)])
    func chanceToSaveIsPromisedOnlyWhereAppCanGiveIt(target: ActionTarget, promises: Bool) {
        for voice in [Voice.plain, .terse] {
            let wording = ActionWording(voice: voice)
            let texts = wording.points(for: .quit, on: target).map(\.id) + [wording.explanation(of: .quit, on: target)]
            #expect(texts.contains { $0.contains("ask you to save") } == promises)
            #expect(texts.contains { $0.contains("Unsaved work may be lost") } != promises)
            for action in [ProcessAction.quit, .restart] {
                let report = wording.explanation(for: .stillRunning, of: action, on: target)
                #expect(report.contains("waiting for you to save") == promises)
            }
        }
        let restart = ActionWording(voice: .plain).explanation(of: .restart, on: target)
        #expect(restart.contains("asks about unsaved work") == promises)
    }

    private static func process(_ pid: Int32, at path: String) -> ProcessRecord {
        ProcessRecord(
            id: ProcessIdentity(pid: pid, startedAt: .distantPast), parent: 1, responsible: nil, coalition: nil,
            name: String(path.split(separator: "/").last ?? ""), executablePath: path
        )
    }
}
