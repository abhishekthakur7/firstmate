import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct StopDialog: View {
    @Environment(\.theme) private var theme
    let request: StopRequest
    let actions: ActionFlow

    var body: some View {
        let wording = ProjectWording(voice: theme.voice)
        let icon = Image(nsImage: NSWorkspace.shared.icon(for: .folder))
        if request.servers.isEmpty {
            Dialog(
                icon: icon,
                title: wording.nothingIdleTitle,
                message: wording.nothingIdleDetail,
                choices: [Dialog.Choice("OK", role: .standard) { actions.closePrompt() }]
            )
        } else {
            question(wording, icon: icon)
        }
    }

    private func question(_ wording: ProjectWording, icon: Image) -> some View {
        Dialog(
            icon: icon,
            title: wording.question(request),
            items: request.servers.map { status in
                Dialog.Item(
                    id: status.id,
                    title: status.projectName,
                    detail: status.server.name,
                    tag: wording.ports(status.server.ports),
                    value: wording.memory(status.memory)
                )
            },
            message: wording.consequence(request),
            choices: [
                Dialog.Choice("Cancel", role: .cancel) { actions.closePrompt() },
                Dialog.Choice(wording.stopTitle(request), role: .standard) { actions.carryOut(request) },
            ]
        )
    }
}
