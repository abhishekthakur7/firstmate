import SwiftUI

extension PebbleTheme {
    func dialog(_ content: Dialog) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 16) {
                content.icon.resizable().frame(width: 56, height: 56)
                VStack(alignment: .leading, spacing: 9) {
                    Text(content.title).font(.system(size: 20, weight: .semibold, design: .rounded))
                    ForEach(content.points) { point in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: point.symbol)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.action)
                                .frame(width: 17)
                            Text(point.text)
                        }
                    }
                    if !content.items.isEmpty { list(content.items) }
                    Text(content.message)
                        .font(content.points.isEmpty ? typography.body : typography.caption)
                        .foregroundStyle(content.points.isEmpty ? palette.ink : palette.secondaryInk)
                }
                .font(typography.body)
                .fixedSize(horizontal: false, vertical: true)
            }
            content.content
            HStack(spacing: 9) {
                ForEach(content.alternatives) { choice in
                    Button(choice.title, action: choice.perform)
                        .buttonStyle(PebbleButtonStyle(theme: self, kind: .quiet, ink: palette.problem))
                }
                Spacer()
                ForEach(content.answers) { choice in
                    Button(choice.title, action: choice.perform)
                        .buttonStyle(PebbleButtonStyle(theme: self, kind: kind(of: choice.role)))
                        .keyboardShortcut(choice.shortcut)
                }
            }
        }
        .padding(24)
        .frame(width: 440)
        .presentationBackground(palette.card)
    }

    private func list(_ items: [Dialog.Item]) -> some View {
        DialogItems(items: items, rowHeight: 34) { item in
            HStack(spacing: 8) {
                Text(item.title).fontWeight(.semibold)
                Text(item.detail).foregroundStyle(palette.secondaryInk).frame(maxWidth: .infinity, alignment: .leading)
                Text(item.tag).fontWeight(.semibold).foregroundStyle(palette.action)
                Text(item.value).frame(minWidth: 56, alignment: .trailing)
            }
            .font(typography.label)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(palette.well, in: .rect(cornerRadius: 16))
    }

    private func kind(of role: Dialog.Choice.Role) -> PebbleButtonStyle.Kind {
        switch role {
        case .cancel, .other, .alternative: .plain
        case .standard: .prominent
        case .destructive: .destructive
        }
    }
}
