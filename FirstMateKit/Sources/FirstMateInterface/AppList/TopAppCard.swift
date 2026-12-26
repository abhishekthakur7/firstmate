import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct TopAppCard<Figures: Summable>: View {
    @Environment(\.theme) private var theme
    @Environment(ActionFlow.self) private var actions
    let usage: AppUsage<Figures>
    let value: String
    let remark: String
    var concern: MacConcern?

    var body: some View {
        let isCulprit = concern?.isProblem == true && concern?.app == usage.app
        SpotlightCard(
            title: theme.voice.topAppTitle,
            icon: usage.app.icon,
            name: usage.app.name,
            detail: theme.voice.processCount(usage.processes.count),
            value: value,
            remark: remark,
            command: actions.quitCommand(for: ActionTarget(usage), isCulprit: isCulprit),
            onCommandHover: isCulprit ? { actions.isPointerOnCulprit = $0 } : nil
        )
    }
}
