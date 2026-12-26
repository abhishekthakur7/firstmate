import SwiftUI

struct PopoverTabStrip: View {
    @Environment(\.theme) private var theme
    let tabs: [PopoverTab]
    let selection: Binding<PopoverTab.ID>
    let height: CGFloat
    let selectedFill: Color
    let tintsSelectionBySubject: Bool

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, content: button)
        }
        .padding(3)
        .background(theme.controls.fill, in: .capsule)
    }

    private func button(for tab: PopoverTab) -> some View {
        let isSelected = tab.id == selection.wrappedValue
        return Button {
            selection.wrappedValue = tab.id
        } label: {
            Image(systemName: tab.symbol)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(ink(of: tab, isSelected: isSelected))
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(selectedFill)
                            .shadow(color: .black.opacity(0.14), radius: 1.5, y: 1)
                    }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .help(tab.title)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func ink(of tab: PopoverTab, isSelected: Bool) -> Color {
        guard isSelected else { return theme.palette.secondaryInk }
        return tintsSelectionBySubject ? theme.palette.hue(of: tab.subject) : theme.palette.ink
    }
}
