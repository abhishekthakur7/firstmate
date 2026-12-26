import SwiftUI

struct PebbleSearchField: View {
    @FocusState private var isFocused: Bool
    let theme: PebbleTheme
    let content: SearchContent

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(theme.palette.tertiaryInk)
            TextField(
                content.prompt,
                text: content.text,
                prompt: Text(content.prompt).foregroundStyle(theme.palette.tertiaryInk)
            )
            .textFieldStyle(.plain)
            .focused($isFocused)
            .defaultFocus($isFocused, false)
            .onExitCommand {
                content.text.wrappedValue = ""
                isFocused = false
            }
            if content.text.wrappedValue.isEmpty {
                Text("⌘F").foregroundStyle(theme.palette.tertiaryInk).accessibilityHidden(true)
            } else {
                Button("Clear", systemImage: "xmark") { content.text.wrappedValue = "" }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.palette.secondaryInk)
            }
        }
        .font(.system(size: 13.5))
        .padding(.horizontal, 13)
        .frame(width: 220, height: 36)
        .background { PebbleCardSurface(theme: theme, radius: 18) }
        .overlay {
            Capsule().strokeBorder(isFocused ? theme.palette.action.opacity(0.45) : .clear, lineWidth: 3).padding(-3)
        }
        .contentShape(.capsule)
        .onTapGesture { isFocused = true }
        .onChange(of: content.focusRequests) { isFocused = true }
    }
}
