import SwiftUI

struct PebbleShell: View {
    @Environment(\.reducesMotion) private var reducesMotion
    let theme: PebbleTheme
    let content: ShellContent

    private var showsSidebar: Bool { content.showsSidebar.wrappedValue }

    var body: some View {
        HStack(spacing: 0) {
            if showsSidebar {
                PebbleSidebar(theme: theme, content: content)
                    .frame(width: 228)
                    .transition(.move(edge: .leading))
            }
            VStack(spacing: 0) {
                toolbar
                content.page
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .animation(reducesMotion ? nil : .snappy, value: showsSidebar)
        .background(theme.palette.page)
        .ignoresSafeArea(edges: .top)
        .toolbar(removing: .title)
        .toolbar {
            // macOS gives a window with a toolbar a taller title bar and insets its buttons to match.
            // The toolbar holds only a spacer because an item would take clicks from the views below it.
            ToolbarSpacer(.flexible)
        }
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
    }

    private var toolbar: some View {
        HStack(spacing: 12) {
            roundButton("sidebar.left", showsSidebar ? "Hide the sidebar" : "Show the sidebar") {
                content.showsSidebar.wrappedValue.toggle()
            }
            Group {
                Text(content.title).font(.system(size: 16, weight: .semibold, design: .rounded))
                Text(content.subtitle).font(theme.typography.caption).foregroundStyle(theme.palette.tertiaryInk)
            }
            .allowsHitTesting(false)
            Spacer()
            if let share = content.share {
                roundButton("square.and.arrow.up", "Share a picture of these readings", action: share)
            }
            if let search = content.search {
                PebbleSearchField(theme: theme, content: search).background { WindowDragBlocker() }
            }
        }
        .padding(.leading, showsSidebar ? 18 : 92)
        .padding(.trailing, 24)
        .frame(height: 58)
        .background { TitleBarArea() }
    }

    private func roundButton(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15))
                .foregroundStyle(theme.palette.secondaryInk)
                .frame(width: 36, height: 36)
                .background { PebbleCardSurface(theme: theme, radius: 18) }
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .background { WindowDragBlocker() }
        .help(title)
        .accessibilityLabel(title)
    }
}

extension PebbleTheme {
    func shell(_ content: ShellContent) -> some View {
        PebbleShell(theme: self, content: content)
    }
}
