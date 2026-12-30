import SwiftUI

extension NativeTheme {
    func settingsGroup(_ content: SettingsGroup) -> some View {
        titledRows(content.title) {
            ForEach(content.settings) { setting in
                HStack {
                    Text(setting.title)
                    Spacer()
                    setting.control
                }
                .padding(.vertical, 10)
                .overlay(alignment: .top) { separator(above: setting, in: content.settings) }
            }
        }
    }

    func settingsSection(_ content: SettingsSection) -> some View {
        titledRows(content.title) {
            ForEach(content.lines) { line in
                let layout = line.kind == .pictures
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                    : AnyLayout(HStackLayout(spacing: 12))
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(line.title)
                        Text(line.note).font(typography.caption).foregroundStyle(palette.secondaryInk)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    line.control
                }
                .font(typography.body)
                .padding(.vertical, 8)
                .frame(minHeight: 42)
                .overlay(alignment: .top) { separator(above: line, in: content.lines) }
            }
        }
    }

    func titledRows(_ title: String, footnote: String? = nil, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(typography.emphasis).padding(.leading, 10)
            VStack(spacing: 0) { rows() }
                .padding(.horizontal, 14)
                .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
            if let footnote {
                Text(footnote)
                    .font(typography.caption)
                    .foregroundStyle(palette.secondaryInk)
                    .padding(.leading, 10)
            }
        }
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
    }

    func choiceTile(_ content: ChoiceTileContent) -> some View {
        VStack(spacing: 5) {
            content.thumbnail
                .frame(width: 74, height: 48)
                .clipShape(.rect(cornerRadius: 8))
                .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(palette.line) }
                .padding(3)
                .overlay {
                    RoundedRectangle(cornerRadius: 11)
                        .strokeBorder(content.isSelected ? palette.action : .clear, lineWidth: 2.5)
                }
            Text(content.title)
                .font(.system(size: 11, weight: content.isSelected ? .semibold : .regular))
        }
    }

    func flagChoices(_ content: FlagChoices) -> some View {
        HStack(spacing: 13) {
            ForEach(content.options) { Toggle($0.title, isOn: $0.isOn).toggleStyle(.checkbox) }
        }
        .font(typography.label)
        .fixedSize()
    }

    func pictureChoice(_ content: PictureChoice) -> some View {
        HStack(alignment: .top, spacing: 9) {
            ForEach(content.options) { option in
                let isSelected = option.id == content.selection.wrappedValue
                Button {
                    content.selection.wrappedValue = option.id
                } label: {
                    VStack(spacing: 6) {
                        option.picture
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(controls.fill, in: .rect(cornerRadius: 10))
                            .clipShape(.rect(cornerRadius: 10))
                            .overlay {
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(isSelected ? palette.action : .clear, lineWidth: 2.5)
                                    .padding(-2.5)
                            }
                        Text(option.title).font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.bottom, 2)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(content.name)
    }

    func choiceMenuLabel(_ title: String) -> some View {
        HStack(spacing: 6) {
            Text(title).font(controls.font)
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 9, weight: .semibold))
                .accessibilityHidden(true)
                .foregroundStyle(palette.secondaryInk)
        }
        .padding(.leading, 11)
        .padding(.trailing, 8)
        .frame(height: controls.height)
        .background(controls.fill, in: .capsule)
        .contentShape(.capsule)
    }
}
