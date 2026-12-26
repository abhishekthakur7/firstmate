import SwiftUI

struct NativeSidebarRow: View {
    @State private var isHovered = false
    let theme: NativeTheme
    let item: SidebarItem
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 8) {
                Image(systemName: item.symbol)
                    .font(.system(size: 14))
                    .foregroundStyle(theme.palette.hue(of: item.subject))
                    .frame(width: 20)
                Text(item.title).fontWeight(isSelected ? .semibold : .regular)
                Spacer()
                HeldWhileHidden(latest: item.value) { value in
                    if let value {
                        Text(value).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
                    }
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 30)
            .background(fill, in: .rect(cornerRadius: 9))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var fill: Color {
        if isSelected { return theme.palette.selection }
        return isHovered ? theme.palette.selection.opacity(0.5) : .clear
    }
}
