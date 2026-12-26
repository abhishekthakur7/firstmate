import SwiftUI

/// Uses the system's split view because it brings the Liquid Glass sidebar and toolbar with it.
struct NativeShell: View {
    @FocusState private var isSearchFocused: Bool
    let theme: NativeTheme
    let content: ShellContent

    var body: some View {
        NavigationSplitView(columnVisibility: columnVisibility) {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(content.scrollingSections) { section in
                    if !section.title.isEmpty {
                        Text(section.title)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(theme.palette.secondaryInk)
                            .padding(EdgeInsets(top: 8, leading: 8, bottom: 2, trailing: 8))
                    }
                    rows(section.items)
                }
                Spacer()
                rows(content.footerItems)
            }
            .padding(10)
            .navigationSplitViewColumnWidth(208)
        } detail: {
            page
                .background(theme.palette.page)
                .navigationTitle(content.title)
                .navigationSubtitle(content.subtitle)
                .toolbar {
                    if let share = content.share {
                        ToolbarItem {
                            Button("Share", systemImage: "square.and.arrow.up", action: share)
                                .help("Share a picture of these readings")
                        }
                    }
                }
        }
    }

    private var columnVisibility: Binding<NavigationSplitViewVisibility> {
        Binding { content.showsSidebar.wrappedValue ? .all : .detailOnly } set: {
            content.showsSidebar.wrappedValue = $0 != .detailOnly
        }
    }

    @ViewBuilder private var page: some View {
        if let search = content.search {
            content.page
                .searchable(text: search.text, placement: .toolbar, prompt: search.prompt)
                .searchFocused($isSearchFocused)
                .onChange(of: search.focusRequests) { isSearchFocused = true }
        } else {
            content.page
        }
    }

    private func rows(_ items: [SidebarItem]) -> some View {
        ForEach(items) { item in
            NativeSidebarRow(theme: theme, item: item, isSelected: item.id == content.selection.wrappedValue) {
                content.selection.wrappedValue = item.id
            }
        }
    }
}

extension NativeTheme {
    func shell(_ content: ShellContent) -> some View {
        NativeShell(theme: self, content: content)
    }
}
