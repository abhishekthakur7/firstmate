import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct PermissionSettings: View {
    @Environment(\.theme) private var theme
    @Environment(PermissionCenter.self) private var permissions

    var body: some View {
        let wording = PermissionWording(voice: theme.voice)
        SettingsSection("Permissions", symbol: "hand.raised", subject: .energy, lines: permissions.all.map { permission in
            .init(wording.title(of: permission), note: wording.note(for: permission, state: permissions.state(of: permission))) {
                permissions.control(for: permission)
            }
        })
    }
}
