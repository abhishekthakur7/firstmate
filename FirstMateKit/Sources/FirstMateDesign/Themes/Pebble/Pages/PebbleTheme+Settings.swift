import SwiftUI

extension PebbleTheme {
    func settingsGroup(_ content: SettingsGroup) -> some View {
        VStack(alignment: .leading, spacing: metrics.cardSpacing) {
            ForEach(content.settings) { setting in
                VStack(alignment: .leading, spacing: 12) {
                    settingsHeading(setting.title, symbol: setting.symbol, subject: setting.subject)
                    setting.control
                }
                .padding(metrics.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background { PebbleCardSurface(theme: self) }
            }
        }
        .frame(maxWidth: 460)
    }

    func settingsSection(_ content: SettingsSection) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsHeading(content.title, symbol: content.symbol, subject: content.subject)
            ForEach(content.lines) { line in
                let layout = line.kind == .flags
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                    : AnyLayout(HStackLayout(spacing: 12))
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(line.title).font(typography.emphasis)
                        Text(line.note)
                            .font(typography.caption)
                            .foregroundStyle(palette.secondaryInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    line.control
                }
            }
        }
        .padding(metrics.cardPadding)
        .frame(maxWidth: 460, alignment: .leading)
        .background { PebbleCardSurface(theme: self) }
    }

    func settingsHeading(_ title: String, symbol: String, subject: Subject) -> some View {
        HStack(spacing: 10) {
            PebbleBadge(symbol: symbol, color: palette.hue(of: subject), size: 30)
            Text(title).font(typography.sectionTitle)
        }
    }

    func choiceTile(_ content: ChoiceTileContent) -> some View {
        VStack(spacing: 7) {
            content.thumbnail
                .frame(height: 56)
                .clipShape(.rect(cornerRadius: 11))
                .overlay { RoundedRectangle(cornerRadius: 11).strokeBorder(palette.line) }
            Text(content.title).font(typography.labelValue)
        }
        .padding(7)
        .frame(maxWidth: .infinity)
        .background { PebbleCardSurface(theme: self, radius: 16) }
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(content.isSelected ? palette.action : .clear, lineWidth: 2.5)
        }
    }

    func flagChoices(_ content: FlagChoices) -> some View {
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(content.options) { option in
                let isOn = option.isOn.wrappedValue
                Button {
                    option.isOn.wrappedValue.toggle()
                } label: {
                    HStack(spacing: 5) {
                        if isOn { Image(systemName: "checkmark").font(.system(size: 9.5, weight: .bold)) }
                        Text(option.title).font(.system(size: 12.5, weight: .medium))
                    }
                    .foregroundStyle(isOn ? palette.action : palette.secondaryInk)
                    .padding(.horizontal, 10)
                    .frame(height: 26)
                    .background(isOn ? palette.action.opacity(0.15) : palette.well, in: .capsule)
                    .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? [.isToggle, .isSelected] : .isToggle)
            }
        }
    }

    func pictureChoice(_ content: PictureChoice) -> some View {
        ChoiceMenu(content.name, selection: content.selection, options: content.options.map { ($0.id, $0.title) })
    }

    func choiceMenuLabel(_ title: String) -> some View {
        Text(title)
            .font(controls.selectedFont)
            .foregroundStyle(palette.action)
            .padding(.horizontal, 11)
            .frame(height: 24)
            .background(palette.action.opacity(0.15), in: .capsule)
            .contentShape(.capsule)
    }
}
