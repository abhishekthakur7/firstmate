import SwiftUI

struct MuteButton: View {
    @Environment(\.theme) private var theme
    let app: String
    let isMuted: Binding<Bool>
    let size: CGFloat

    var body: some View {
        let palette = theme.palette
        Button { isMuted.wrappedValue.toggle() } label: {
            Image(systemName: isMuted.wrappedValue ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundStyle(isMuted.wrappedValue ? palette.problem : palette.ink)
                .frame(width: size, height: size)
                .background(isMuted.wrappedValue ? palette.problem.opacity(0.14) : palette.well, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .help(isMuted.wrappedValue ? "Unmute" : "Mute")
        .accessibilityLabel("\(isMuted.wrappedValue ? "Unmute" : "Mute") \(app)")
    }
}
