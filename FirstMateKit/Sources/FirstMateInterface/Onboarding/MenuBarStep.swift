import FirstMateDesign
import SwiftUI

struct MenuBarStep: View {
    let choices: MenuBarChoices
    @State private var examples: [MenuBarReading] = []

    var body: some View {
        MenuBarSetup(preview: choices.preview, readings: choices.readings, styles: choices.styles(examples: examples))
            .task { await choices.gatherExamples(into: $examples) }
    }
}
