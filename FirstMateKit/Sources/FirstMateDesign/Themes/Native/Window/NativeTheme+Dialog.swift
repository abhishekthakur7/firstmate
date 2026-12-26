import SwiftUI

extension NativeTheme {
    func dialog(_ content: Dialog) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            content.icon.resizable().frame(width: 54, height: 54)
                .overlay(alignment: .bottomTrailing) {
                    if let badge = content.badge { symbol(for: badge).offset(x: 7, y: 4) }
                }
                .padding(.bottom, 8)
            Text(content.title).font(.system(size: 14, weight: .bold))
            if !content.items.isEmpty { list(content.items).padding(.vertical, 6) }
            Text(content.message).font(typography.label).fixedSize(horizontal: false, vertical: true)
            content.content?.padding(.top, 12)
            HStack(spacing: 8) {
                ForEach(content.alternatives) { button(for: $0) }
                Spacer()
                ForEach(content.answers) { button(for: $0) }
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .padding(.top, 12)
        }
        .padding(20)
        .frame(width: 420)
    }

    private func list(_ items: [Dialog.Item]) -> some View {
        DialogItems(items: items, rowHeight: 40) { item in
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(item.title).fontWeight(.semibold)
                    Text(item.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
                Spacer(minLength: 0)
                Text(item.tag).foregroundStyle(palette.secondaryInk)
                Text(item.value).frame(minWidth: 56, alignment: .trailing)
            }
            .font(typography.label)
            .overlay(alignment: .top) { separator(above: item, in: items).offset(y: -4) }
        }
        .padding(.horizontal, 12)
        .background(palette.card, in: .rect(cornerRadius: 10))
    }

    @ViewBuilder private func button(for choice: Dialog.Choice) -> some View {
        switch choice.role {
        case .cancel, .standard, .other:
            Button(choice.title, action: choice.perform).keyboardShortcut(choice.shortcut)
        case .destructive, .alternative:
            Button(choice.title, action: choice.perform).tint(palette.problem).foregroundStyle(palette.problem)
        }
    }

    @ViewBuilder private func symbol(for badge: Dialog.Badge) -> some View {
        switch badge {
        case .warning:
            Image(systemName: "exclamationmark.triangle.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, .orange)
                .font(.system(size: 21))
        case .pause:
            Image(systemName: "pause.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(palette.actionInk)
                .frame(width: 24, height: 24)
                .background(palette.action, in: .rect(cornerRadius: 7))
        }
    }
}
