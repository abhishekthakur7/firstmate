import SwiftUI

extension NativeTheme {
    func opening(_ content: PageOpening) -> some View {
        EmptyView()
    }

    func card(_ content: CardContent) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if let switcher = content.switcher {
                    switcher
                } else {
                    TermText(content.title).font(typography.cardTitle).accessibilityAddTraits(.isHeader)
                }
                Spacer()
                if let detail = content.detail { Text(detail).font(typography.caption) }
                content.accessory?.foregroundStyle(palette.ink)
            }
            .foregroundStyle(palette.secondaryInk)
            content.content
        }
        .padding(metrics.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
    }

    func breakdown(_ content: Breakdown) -> some View {
        VStack(spacing: 3) {
            switch content.size {
            case .supporting:
                Spacer(minLength: 4)
                ForEach(content.parts) { LabeledFigure($0.label, value: $0.value) }
            case .card:
                NativeBreakdownBar(parts: content.parts, track: palette.track, height: 8).padding(.vertical, 3)
                ForEach(content.parts) { LabeledFigure($0.label, value: $0.value, marker: $0.color) }
            case .page:
                NativeBreakdownBar(parts: content.parts, track: palette.track, height: 12).padding(.vertical, 4)
                BreakdownLegend(parts: content.parts, iconSize: 18, spacing: 7)
            }
        }
    }

    func period(_ content: PeriodCard) -> some View {
        Card(content.title) {
            VStack(alignment: .leading, spacing: 3) {
                LabeledFigure("Average", value: content.average)
                LabeledFigure("Peak", value: content.peak)
                if let supplement = content.supplement {
                    Spacer(minLength: 4)
                    TermText(supplement.label).font(typography.label).foregroundStyle(palette.secondaryInk)
                    Text(supplement.value).font(typography.sectionTitle)
                    Text(supplement.note).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
            }
        }
    }

    func spotlight(_ content: SpotlightCard) -> some View {
        Card(content.title) {
            HStack(spacing: 8) {
                content.icon.resizable().frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 1) {
                    Text(content.name).font(typography.emphasis)
                    Text(content.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
                .lineLimit(1)
            }
            Spacer(minLength: 4)
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(content.value).font(typography.sectionTitle)
                    Text(content.remark).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
                if let command = content.command {
                    Spacer(minLength: 4)
                    Button(command.menuTitle, action: command.perform)
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .disabled(!command.isEnabled)
                }
            }
        }
    }

    func ranking(_ content: Ranking) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            VStack(alignment: .leading, spacing: 1) {
                Text(content.title).font(typography.labelValue)
                Text(content.subtitle).font(typography.caption).foregroundStyle(palette.secondaryInk)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            if content.entries.isEmpty {
                Text(content.emptyText).font(typography.label).foregroundStyle(palette.secondaryInk)
            }
            ForEach(content.entries) { entry in
                RankingRow(entry: entry) {
                    HStack(alignment: .top, spacing: 7) {
                        entry.icon.resizable().frame(width: 16, height: 16)
                        VStack(spacing: 3) {
                            HStack {
                                Text(entry.name).lineLimit(1).help(entry.name)
                                Spacer(minLength: 4)
                                Text(entry.value)
                            }
                            .font(typography.label)
                            MeterBar(fraction: entry.fraction, color: content.color, height: 5)
                        }
                    }
                }
            }
        }
        .padding(.leading, 15)
        .overlay(alignment: .leading) { palette.line.frame(width: 1) }
    }
}
