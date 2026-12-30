import SwiftUI

struct PebbleSidebar: View {
    let theme: PebbleTheme
    let content: ShellContent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(content.scrollingSections) { section in
                        if !section.title.isEmpty {
                            Text(section.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(theme.palette.tertiaryInk)
                                .padding(EdgeInsets(top: 12, leading: 10, bottom: 5, trailing: 10))
                        }
                        rows(section.items)
                    }
                }
                // The room above and below keeps the shadow of a selected row from being cut off.
                .padding(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 0) { rows(content.footerItems) }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 14, trailing: 12))
        }
        .frame(maxHeight: .infinity)
        .background(theme.palette.sidebar)
    }

    private var header: some View {
        HStack(spacing: 9) {
            // SwiftUI finds images by name only in an asset catalog, and draws nothing for a loose file.
            if let mark = Bundle.module.image(forResource: "firstmate-mark") {
                Image(nsImage: mark).resizable().frame(width: 26, height: 26).accessibilityHidden(true)
            }
            Text("First Mate").font(.system(size: 19, weight: .semibold, design: .rounded))
        }
        .padding(EdgeInsets(top: 58, leading: 20, bottom: 10, trailing: 20))
        .frame(maxWidth: .infinity, alignment: .leading)
        .allowsHitTesting(false)
        .background { TitleBarArea() }
    }

    private func rows(_ items: [SidebarItem]) -> some View {
        ForEach(items) { item in
            PebbleSidebarRow(theme: theme, item: item, isSelected: item.id == content.selection.wrappedValue) {
                content.selection.wrappedValue = item.id
            }
        }
    }
}
