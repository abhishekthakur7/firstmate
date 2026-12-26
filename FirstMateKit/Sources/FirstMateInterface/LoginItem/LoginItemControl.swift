import FirstMateDesign
import SwiftUI

struct LoginItemControl: View {
    @Environment(\.theme) private var theme
    let preference: LoginItemPreference

    var body: some View {
        if preference.state == .blocked {
            Button("Open System Settings") { preference.openSettings() }.buttonStyle(PillButtonStyle())
        } else {
            Toggle(
                LoginItemWording(voice: theme.voice).title,
                isOn: Binding { preference.state == .on } set: { preference.setEnabled($0) }
            )
            .toggleStyle(.switch)
            .labelsHidden()
            .tint(theme.palette.action)
        }
    }
}
