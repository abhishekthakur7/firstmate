import SwiftUI

extension View {
    /// Reports false as well when the view disappears from under the pointer, which `onHover` does not.
    @ViewBuilder func reportsPointer(to report: ((Bool) -> Void)?) -> some View {
        if let report {
            onHover(perform: report).onDisappear { report(false) }
        } else {
            self
        }
    }
}
