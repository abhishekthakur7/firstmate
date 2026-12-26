import SwiftUI

public struct PeriodCard: View {
    public struct Supplement {
        let label: String
        let value: String
        let note: String

        public init(label: String, value: String, note: String) {
            self.label = label
            self.value = value
            self.note = note
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let average: String
    let peak: String
    let peakTime: String
    let supplement: Supplement?

    public init(title: String, average: String, peak: String, peakTime: String, supplement: Supplement?) {
        self.title = title
        self.average = average
        self.peak = peak
        self.peakTime = peakTime
        self.supplement = supplement
    }

    public var body: some View {
        AnyView(theme.period(self))
    }
}
