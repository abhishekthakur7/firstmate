import SwiftUI

struct TimelineMarks: View {
    @Environment(\.theme) private var theme
    let marks: [TimelineChart.Mark]
    let plot: TimelinePlot

    var body: some View {
        ZStack {
            ForEach(marks) { mark in
                Button(action: mark.open) {
                    Circle()
                        .fill(mark.isChosen ? theme.palette.problem : theme.palette.page)
                        .strokeBorder(theme.palette.problem, lineWidth: 2)
                        .frame(width: mark.isChosen ? 12 : 8, height: mark.isChosen ? 12 : 8)
                        .frame(width: 18, height: 18)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .help(mark.label)
                .accessibilityLabel(mark.label)
                .accessibilityAddTraits(mark.isChosen ? .isSelected : [])
                .position(x: plot.x(at: mark.age), y: plot.frame.maxY)
                .zIndex(mark.isChosen ? 1 : 0)
            }
        }
    }
}
