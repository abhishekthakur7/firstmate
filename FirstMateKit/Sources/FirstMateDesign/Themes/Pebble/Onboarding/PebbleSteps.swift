import SwiftUI

/// Progress drawn as a paper boat that takes one more mouse aboard with every step.
struct PebbleSteps: View {
    private static let seatWidth: CGFloat = 16

    @Environment(\.reducesMotion) private var reducesMotion
    let theme: PebbleTheme
    let step: Int
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                ForEach(1...count, id: \.self) { seat in
                    ZStack(alignment: .bottom) {
                        Circle().fill(theme.palette.track).frame(width: 5, height: 5).padding(.bottom, 12)
                            .opacity(seat <= step ? 0 : 1)
                        CrewMouse(height: 24)
                            .offset(y: seat <= step ? 0 : 24)
                    }
                    .frame(width: Self.seatWidth, height: 28, alignment: .bottom)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 2)
            .clipped()
            .overlay(alignment: .bottom) { PaperHull().frame(height: 13) }
            .animation(reducesMotion ? nil : .bouncy(duration: 0.4), value: step)
            Text("Step \(step) of \(count)").font(theme.typography.label).foregroundStyle(theme.palette.tertiaryInk)
        }
        .accessibilityElement(children: .combine)
    }
}
