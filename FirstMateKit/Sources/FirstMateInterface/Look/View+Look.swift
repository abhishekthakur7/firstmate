import FirstMateDesign
import SwiftUI

extension View {
    func look(_ look: LookPreferences) -> some View {
        environment(\.theme, look.theme)
            .environment(\.prefersReducedMotion, look.reducesMotion)
            .environment(\.rehearsedMascotState, look.rehearsedMascotState)
    }
}
