import SwiftUI

extension PebbleTheme {
    func opening(_ content: PageOpening) -> some View {
        HStack(spacing: 18) {
            if let mascot = content.mascot {
                Mascot(mascot, size: 104).padding(.vertical, -8)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(content.title).font(typography.opening)
                if let detail = content.detail {
                    Text(detail).font(typography.openingDetail).foregroundStyle(palette.secondaryInk)
                }
            }
        }
        .padding(.vertical, content.mascot == nil ? 6 : 0)
        .accessibilityElement(children: .combine)
    }

    func card(_ content: CardContent) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if let switcher = content.switcher {
                    switcher
                } else {
                    TermText(content.title).font(typography.cardTitle).accessibilityAddTraits(.isHeader)
                }
                if let accessory = content.accessory {
                    Spacer()
                    accessory
                }
            }
            content.content
            if let detail = content.detail {
                Text(detail).font(typography.caption).foregroundStyle(palette.tertiaryInk).lineLimit(1)
            }
        }
        .padding(metrics.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { PebbleCardSurface(theme: self) }
    }

    func breakdown(_ content: Breakdown) -> some View {
        VStack(spacing: 6) {
            PebbleBreakdownBar(parts: content.parts, track: palette.track, height: content.size == .page ? 36 : 14)
            if content.size == .page {
                BreakdownLegend(parts: content.parts, iconSize: 21, spacing: 9).padding(.top, 4)
            } else {
                ForEach(content.parts) { LabeledFigure($0.label, value: $0.value, marker: $0.color) }
            }
        }
        .padding(.top, 2)
    }

    func period(_ content: PeriodCard) -> some View {
        Card(content.title) {
            Figure(content.average, unit: " average")
            VStack(alignment: .leading, spacing: 6) {
                LabeledFigure("Peak, at \(content.peakTime)", value: content.peak)
                if let supplement = content.supplement {
                    LabeledFigure(supplement.label, value: supplement.value)
                    Text(supplement.note).font(typography.caption).foregroundStyle(palette.tertiaryInk)
                }
            }
            .padding(.top, 4)
        }
    }

    func spotlight(_ content: SpotlightCard) -> some View {
        Card(content.title) {
            HStack(spacing: 10) {
                content.icon.resizable().frame(width: 38, height: 38)
                VStack(alignment: .leading, spacing: 1) {
                    Text(content.name).font(typography.emphasis)
                    Text(content.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
                .lineLimit(1)
            }
            Figure(content.value, remark: content.remark).padding(.top, 2)
            if let command = content.command {
                Spacer(minLength: 0)
                Button(action: command.perform) {
                    Text(command.menuTitle).frame(maxWidth: .infinity)
                }
                .buttonStyle(PebbleButtonStyle(theme: self, kind: .quiet, ink: palette.problem, height: 28))
                .disabled(!command.isEnabled)
                .reportsPointer(to: content.onCommandHover)
            }
        }
    }

    func ranking(_ content: Ranking) -> some View {
        VStack(alignment: .leading, spacing: 9) {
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
                    HStack(spacing: 8) {
                        entry.icon.resizable().frame(width: 19, height: 19)
                        Text(entry.name).lineLimit(1).help(entry.name)
                        Spacer(minLength: 4)
                        Text(entry.value).foregroundStyle(palette.secondaryInk).lineLimit(1).layoutPriority(1)
                    }
                    .font(typography.label)
                }
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(palette.well, in: .rect(cornerRadius: 18))
    }
}
