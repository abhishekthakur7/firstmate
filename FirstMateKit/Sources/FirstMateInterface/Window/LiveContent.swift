import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct LiveContent<Value: Reading, Content: View>: View {
    let live: LiveReading<Value>
    @ViewBuilder let content: (ReadingSnapshot<Value>) -> Content

    var body: some View {
        HeldWhileHidden { live.snapshot } content: { snapshot in
            if let snapshot {
                content(snapshot)
            } else {
                EmptyState(mascot: .gathering, title: "Taking the first reading…")
            }
        }
    }
}
