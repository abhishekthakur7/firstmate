import SwiftUI

struct PebbleSidebarRow: View {
    @State private var isHovered = false
    let theme: PebbleTheme
    let item: SidebarItem
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 10) {
                PebbleBadge(symbol: item.symbol, color: theme.palette.hue(of: item.subject), size: 28)
                Text(item.title).font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                Spacer(minLength: 0)
                HeldWhileHidden(latest: item.value) { value in
                    if let value {
                        Text(value)
                            .font(theme.typography.caption)
                            .foregroundStyle(theme.palette.secondaryInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .layoutPriority(1)
                    }
                }
            }
            .padding(EdgeInsets(top: 0, leading: 7, bottom: 0, trailing: 12))
            .frame(height: 38)
            .background {
                if isSelected {
                    Capsule().fill(theme.palette.selection).shadow(color: .black.opacity(0.10), radius: 3, y: 1)
                } else if isHovered {
                    Capsule().fill(theme.palette.selection.opacity(0.55))
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
