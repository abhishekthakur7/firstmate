import SwiftUI

struct QuickCommandButton: View {
    let command: TableCommand
    let size: CGFloat
    let ink: Color
    let fill: Color

    var body: some View {
        Button(action: command.perform) {
            Image(systemName: command.symbol)
                .font(.system(size: size * 0.5, weight: .bold))
                .foregroundStyle(ink)
                .frame(width: size, height: size)
                .background(fill, in: .circle)
                .frame(minWidth: 24, minHeight: 24)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(command.title)
        .accessibilityLabel(command.title)
    }
}
