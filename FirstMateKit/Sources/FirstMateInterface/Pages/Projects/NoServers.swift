import FirstMateDesign
import SwiftUI

struct NoServers: View {
    @Environment(\.theme) private var theme
    let isLoading: Bool

    var body: some View {
        if isLoading {
            EmptyState(mascot: .gathering, title: "Taking the first reading…")
        } else {
            let wording = ProjectWording(voice: theme.voice)
            EmptyState(mascot: .asleep, title: wording.emptyTitle, detail: wording.emptyDetail)
        }
    }
}
