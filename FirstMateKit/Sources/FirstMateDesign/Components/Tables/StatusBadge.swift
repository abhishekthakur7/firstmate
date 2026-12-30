import SwiftUI

struct StatusBadge: View {
    @Environment(\.theme) private var theme
    let text: String
    let isSelected: Bool

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(isSelected ? theme.palette.selectedRowInk : theme.palette.secondaryInk)
            .padding(.horizontal, 8)
            .frame(height: 18)
            .background(isSelected ? theme.palette.selectedRowInk.opacity(0.2) : theme.palette.track, in: .capsule)
            .fixedSize()
    }
}
